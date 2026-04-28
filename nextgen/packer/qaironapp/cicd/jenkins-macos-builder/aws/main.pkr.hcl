packer {
  required_version = "1.8.0"
  required_plugins {
    amazon = {
      version = "= 1.1.5"
      source = "github.com/hashicorp/amazon"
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

variable "aws_instance_type" {
  type = string
  default = "mac1.metal"
}

variable "root_volume_size_gb" {
  type = number
  default = 150
}

variable "iam_instance_profile" {
  type    = string
  default = env("IAM_INSTANCE_PROFILE")
}

variable "s3_bucket_name" {
  type    = string
  default = env("S3_BUCKET_NAME")
}

variable "amazon_ami_filter" {
  type    = string
  default = "amzn-ec2-macos-13.2.1*"
}

variable "builder_deployment_target_id" {
  type    = string
  default = ""
}

variable "host_resource_group_arn" {
  type    = string
  default = env("MAC_HOST_RESOURCE_GROUP_ARN")
}

variable "license_configuration_arn" {
  type    = string
  default = env("MAC_LICENSE_CONFIGURATION_ARN")
}

variable "ssh_keypair_name" {
  type    = string
  default = ""
}

variable "ssh_private_key_file" {
  type    = string
  default = ""
}

locals {
  common_name_prefix = "jenkins-macos-builder"
  timestamp = regex_replace(timestamp(), "[- TZ:]", "")
}

data "amazon-ami" "macos-builder-ami" {
  region      = var.aws_region
  most_recent = true
  owners      = ["amazon"]
  filters     = {
    architecture        = "x86_64_mac"
    name                = "${var.amazon_ami_filter}"
    root-device-type    = "ebs"
    virtualization-type = "hvm"
  }
}

# source blocks are generated from your builders; a source can be referenced in
# build blocks. A build block runs provisioner and post-processors on a
# source.
source "amazon-ebs" "jenkins-builder-macos" {
  region            = var.aws_region
  profile           = var.aws_profile

  source_ami      = data.amazon-ami.macos-builder-ami.id
  ami_name        = "${local.common_name_prefix}-${local.timestamp}"
  ami_description = "MacOS builder for Jenkins"
  instance_type   = var.aws_instance_type

  skip_create_ami  = false
  force_deregister = true

  license_specifications {
    license_configuration_request {
      license_configuration_arn = "${var.license_configuration_arn}"
    }
  }

  placement {
    host_resource_group_arn = "${var.host_resource_group_arn}"
  }

  subnet_filter {
    filters   = {
      "tag:Name": "macos_asg0",
      "tag:Name": "macos_asg1",
      "tag:Name": "macos_asg2"
    }
    most_free = true
    random    = false
  }

  aws_polling {
    delay_seconds = 10
    max_attempts  = 480
  }

  launch_block_device_mappings {
    device_name = "/dev/sda1"
    volume_size = "${var.root_volume_size_gb}"
    volume_type = "gp3"
    iops        = 3000
    throughput  = 125
    delete_on_termination = true
  }

  ssh_interface    = "private_ip" #TODO: research ssm for build
  ssh_timeout      = "2h"
  ssh_username     = "ec2-user"

  ssh_keypair_name     = var.ssh_keypair_name
  ssh_private_key_file = var.ssh_private_key_file

  tags = {
    Org             = "qairon"
    Dept            = "services"
    Environment     = "dev"
    Role            = "automation"
    Config          = "default"
    GeneratedBy     = "packer"
    Base_AMI_Name   = "{{ .SourceAMIName }}"
  }

  iam_instance_profile = var.iam_instance_profile

}

build {
  name    = "build-test-jenkins-builder-macos"
  sources = ["source.amazon-ebs.jenkins-builder-macos"]

  # setup dir
  provisioner "shell" {
    inline_shebang = "/bin/zsh -l"
    inline = ["mkdir setup"]
  }

  # common configs and scripts
  provisioner "file" {
    source = "common/"
    destination = "setup"
  }

  provisioner "shell" {
    inline_shebang = "/bin/zsh -l"
    inline = ["chmod -R ug+x setup/scripts"]
  }

  # aws specific config and scripts
  provisioner "shell" {
    inline_shebang = "/bin/zsh -l"
    inline = ["mkdir aws"]
  }

  provisioner "file" {
    source = "aws/"
    destination = "aws"
  }

  provisioner "shell" {
    inline_shebang = "/bin/zsh -l"
    inline = ["chmod -R ug+x aws/scripts/"]
  }

  # prepare ebs
  provisioner "shell" {
    inline_shebang = "/bin/zsh -l"
    inline = [
      "echo 'prepare ebs'",
      "aws/scripts/resize_partition.sh"
    ]
  }

  # download binaries
  provisioner "shell" {
    environment_vars = ["S3_BUCKET_NAME=${var.s3_bucket_name}"]
    inline_shebang = "/bin/zsh -le"
    inline = [
      "echo 'download binaries'",
      "cd setup",
      "aws s3 cp s3://$S3_BUCKET_NAME/macos/Command_Line_Tools_for_Xcode_14.2.dmg Command_Line_Tools_for_Xcode.dmg",
      "aws s3 cp s3://$S3_BUCKET_NAME/macos/Xcode_14.2.xip Xcode.xip",
      "aws s3 cp s3://$S3_BUCKET_NAME/macos/helix-core-server.tgz helix-core-server.tgz",
      "aws s3 cp s3://$S3_BUCKET_NAME/macos/P4V.dmg P4V.dmg",
      "aws s3 cp s3://$S3_BUCKET_NAME/macos/commandlinetools-mac-8092744_latest.zip commandlinetools-mac.zip",
      "aws s3 cp s3://$S3_BUCKET_NAME/macos/qcli-v3.8.0 qcli"
    ]
  }

  # setup
  provisioner "shell" {
    inline_shebang = "/bin/zsh -l"
    inline = [
      "echo 'run setup'",
      "cd setup",
      "$SHELL -e scripts/setup.sh"
    ]
  }

  # set ssh login message
  provisioner "shell" {
    inline_shebang = "/bin/zsh -l"
    inline = [
      "echo 'set ssh login message'",
      "sudo /bin/cp -rf aws/configs/private/etc/motd /private/etc/motd",
      "sudo chown root:wheel /private/etc/motd",
      "sudo chmod 644 /private/etc/motd",
      "sudo launchctl stop com.openssh.sshd",
      "sudo launchctl start com.openssh.sshd"
    ]
  }


  # clean ec2-macos-init history
  provisioner "shell" {
    inline_shebang = "/bin/zsh -l"
    inline = [
      "echo 'clean ec2-macos-init history'",
      "$SHELL -e aws/scripts/clean_macos_init_history.sh"
    ]
  }

  # replace ec2-macos-init config
  provisioner "shell" {
    inline_shebang = "/bin/zsh -l"
    inline = [
      "echo 'replace ec2-macos-init config'",
      "sudo /bin/cp -rf aws/configs/usr/local/aws/ec2-macos-init/init.toml /usr/local/aws/ec2-macos-init/init.toml",
      "sudo chown root:wheel /usr/local/aws/ec2-macos-init/init.toml",
      "sudo chmod 644 /usr/local/aws/ec2-macos-init/init.toml"
    ]
  }

  # remove setup folder
  provisioner "shell" {
    inline_shebang = "/bin/zsh -l"
    inline = [
      "echo 'remove setup folder'",
      "rm -rf setup"
    ]
  }
}
