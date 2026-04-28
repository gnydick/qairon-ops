packer {
  required_version = "1.8.0"
  required_plugins {
    amazon = {
      version = ">= 1.1.1"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

variable "aws_region" {
  type    = string
  default = env("AWS_REGION")
}

variable "aws_profile" {
  type    = string
  default = env("AWS_PROFILE")
}

variable "aws_source_ami_filter_name" {
  type    = string
  default = "Windows_Server-2019-English-Full-Base-*"
}

variable "iam_instance_profile" {
  type    = string
  default = env("IAM_INSTANCE_PROFILE")
}

variable "s3_bucket_name" {
  type    = string
  default = env("S3_BUCKET_NAME")
}

variable "root_volume_size_gb" {
  type    = number
  default = 150
}

variable "aws_instance_type" {
  type    = string
  default = "r5a.xlarge"

  validation {
    condition     = !contains(["p3", "p4d", "p4de", "g3", "g4dn", "g5"], split(".", var.aws_instance_type)[0])
    error_message = "Nvidia GPU instance types are currently not supported."
  }
}


locals {

  jenkins_windows_user_account_password = "arn:aws:secretsmanager:us-west-2:126252960572:secret:jenkins_windows_user_account_password20220927202207155900000001-8uQrl7"
  timestamp                             = regex_replace(timestamp(), "[- TZ:]", "")
  instance_prefix                       = split(".", var.aws_instance_type)[0]
  gpu_instances_prefixes_amd            = ["g4ad"]
  gpu_instances_prefixes_nvidia         = ["p3", "p4d", "p4de", "g3", "g4dn", "g5"]
  is_gpu                                = contains(
    concat(local.gpu_instances_prefixes_amd, local.gpu_instances_prefixes_amd),
    local.instance_prefix
  )
  install_amd_gpu_driver    = contains(local.gpu_instances_prefixes_amd, local.instance_prefix)
  install_nvidia_gpu_driver = contains(local.gpu_instances_prefixes_nvidia, local.instance_prefix)
  common_name_prefix        = local.is_gpu ? "jenkins-windows-builder-gpu" : "jenkins-windows-builder"
}

data "amazon-ami" "windows-builder-ami" {
  region      = var.aws_region
  most_recent = true
  owners      = ["amazon"]
  filters     = {
    name                = "${var.aws_source_ami_filter_name}"
    root-device-type    = "ebs"
    virtualization-type = "hvm"
  }

}

# source blocks are generated from your builders; a source can be referenced in
# build blocks. A build block runs provisioner and post-processors on a
# source.
source "amazon-ebs" "jenkins-builder-windows" {
  skip_create_ami      = false
  source_ami           = data.amazon-ami.windows-builder-ami.id
  ami_name             = "${local.common_name_prefix}-${local.timestamp}"
  ami_description      = "Windows builder for Jenkins"
  force_deregister     = true
  instance_type        = var.aws_instance_type
  ssh_keypair_name     = "infra-vpc0-windows-builders"
  ssh_private_key_file  = "~/.ssh/infra-vpc0-windows-builders.pem"

  region         = var.aws_region
  profile        = var.aws_profile
  user_data_file = "./common/bootstrap_win.txt"

  launch_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_type           = "gp3"
    volume_size           = "${var.root_volume_size_gb}"
    delete_on_termination = true
    throughput            = 1000
    iops                  = 10000
  }

  subnet_filter {
    filters = {
      "tag:Name" : "windows_asg0",
      "tag:Name" : "windows_asg1",
      "tag:Name" : "windows_asg2"
    }
    most_free = true
    random    = false
  }
  communicator   = "winrm"
  winrm_insecure = true
  winrm_username = "Administrator"
  winrm_use_ssl  = true

  tags = {
    GeneratedBy   = "Packer"
    Base_AMI_Name = "{{ .SourceAMIName }}"
  }

  iam_instance_profile = var.iam_instance_profile

  aws_polling {
    delay_seconds = 10
    max_attempts  = 480
  }
}

build {
  name    = "build-test-jenkins-builder-windows"
  sources = ["source.amazon-ebs.jenkins-builder-windows"]

  provisioner "powershell" {
    script  = "./aws/setup_awscli.ps1"
  }

  provisioner "powershell" {
    environment_vars = [
      "INSTALL_AMD_GPU_DRIVER=${local.install_amd_gpu_driver}",
      "S3_BUCKET_NAME=${var.s3_bucket_name}"
    ]
    script = "./aws/gpu_amd_radeon_drivers_install.ps1"
  }

  provisioner "windows-restart" {}

  provisioner "powershell" {
    environment_vars = ["S3_BUCKET_NAME=${var.s3_bucket_name}"]
    inline           = [
      "echo 'Download binaries'",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/directx_Jun2010_redist.exe directx_Jun2010_redist.exe",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/vs_buildtools.exe vs_buildtools.exe",
      "aws s3 cp --recursive s3://$${Env:S3_BUCKET_NAME}/windows/vs_offline c:/vs_offline",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/vcredist_x64_2010.exe vcredist_x64_2010.exe",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/vcredist_x64_2015-2022.exe vcredist_x64_2015-2022.exe",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/Git-2.33.0.2-64-bit.exe Git-2.33.0.2-64-bit.exe",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/helix-p4-x64.exe helix-p4-x64.exe",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/jdk-11.0.15_windows-x64_bin.exe jdk-11.0.15_windows-x64_bin.exe",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/qcli-v0.4.4.exe C:/cygwin64/bin/qcli/qcli.exe",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/v19_clang-11.0.1-centos7.exe v19_clang-11.0.1-centos7.exe",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/v20_clang-13.0.1-centos7.exe v20_clang-13.0.1-centos7.exe",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/win10sdk-v10.0.18362.1.exe win10sdk-v10.0.18362.1.exe",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/commandlinetools-win-8092744_latest.zip commandlinetools-win-8092744_latest.zip",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/cygwin-setup-x86_64.exe cygwin-setup-x86_64.exe",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/jce_policy-8.zip jce_policy-8.zip",
      "aws s3 cp s3://$${Env:S3_BUCKET_NAME}/windows/jenkins_tmp jenkins_tmp --recursive"
    ]
  }

  provisioner "powershell" {
    script = "./common/setup.ps1"
    environment_vars = ["S3_BUCKET_NAME=${var.s3_bucket_name}"]
  }

  provisioner "powershell" {
    script           = "./common/setup_jenkins.ps1"
    environment_vars = [      "JENKINS_USER_ACCOUNT_PASSWORD_ARN=${local.jenkins_windows_user_account_password}",
    ]


  }

  provisioner "powershell" {
    inline = [
      "C:\\ProgramData\\Amazon\\EC2-Windows\\Launch\\Scripts\\SendWindowsIsReady.ps1 -Schedule",
      "C:\\ProgramData\\Amazon\\EC2-Windows\\Launch\\Scripts\\InitializeInstance.ps1 -SchedulePerBoot",
      "C:\\ProgramData\\Amazon\\EC2-Windows\\Launch\\Scripts\\SysprepInstance.ps1 -NoShutdown"
    ]
  }
}

