package com.qairon.jenkins.engines.builder

def doit(service_desc, source_repo, source_repo_module, target_repo_mapping, additional_opts) {
    def service_id = service_desc.id
    def build_num = env.BUILD_NUMBER
    def vcs_ref
    def ami_id
    node("packer") {
        (vcs_ref, ami_id) = this.packer_build(
                service_desc, source_repo, source_repo_module, target_repo_mapping, additional_opts)
        def build_id = this.record_build(service_id, build_num, vcs_ref, ami_id)
        currentBuild.description += "\nAMI ID: ${ami_id}\nvcs_ref: ${vcs_ref}"
    }
}

// func: packer_build
// Building packer ami, retrieve ami-id from build log
// variables like IAM_INSTANCE_PROFILE set up in packer pod template inside Jenkins settings
def packer_build(service_desc, source_repo, source_repo_module, target_repo_mapping, additional_opts) {
    stage("packer build") {
        container("packer") {
            checkout scm
            String vcs_ref = params.RELEASE_BRANCH
            if (!vcs_ref?.trim()) {
//             git 2.35.2 security update: "fatal: unsafe repository ('<path_to_dir>' is owned by someone else)"
                sh 'git config --global --add safe.directory $(pwd)'
                vcs_ref = sh(script: 'git rev-parse --short HEAD', returnStdout: true).trim()
            }

            def packer_path = utility.get_path_for_qairon_id(service_desc.id)
            def service_defaults = readJSON text: service_desc.defaults
            def aws_instance_type = service_defaults.build.engine_parameters?.aws_instance_type

            def packer_vars = ''
            if (aws_instance_type) {
                packer_vars = "-var \"aws_instance_type=${aws_instance_type}\""
            }

            dir("nextgen/packer/" + packer_path) {
                String script = """
                    packer init aws
                    packer build ${packer_vars} aws | tee build_log.txt
                """
                sh script: script

                script = "tail -2 build_log.txt  | head -2 | awk 'match(\$0, /ami-.*/) { print substr(\$0, RSTART, RLENGTH) }'"
                ami_id = sh(script: script, returnStdout: true).trim().take(100)
                if (!ami_id) {
                    throw new Exception('AMI creation went wrong: unable to get ami_id from the packer build output.')
                }
                return [vcs_ref, ami_id]
            }
        }
    }
}


def record_build(service_id, build_num, vcs_ref, ami_id) {
    stage('record build') {
        container(name: 'qcli') {
            def script = $/qcli build create $service_id ${build_num} ${vcs_ref}/$
            def result = sh(script: script, returnStdout: true).trim()
            return result
        }
    }
}

def share_ami(target_repo_mapping, ami_id) {
    stage('share ami') {
        container(name: 'aws-cli') {
            for (item in target_repo_mapping) {
                def repo_defaults = readJSON text: item.repo.defaults
                def account_id = repo_defaults.get("account_id")
                sh "aws ec2 modify-image-attribute --image-id ${ami_id} --launch-permission \"Add=[{UserId=${account_id}}]\""
            }
        }
    }
}


def get_image_data(ami_id) {
    container(name: 'aws-cli') {
        def script = $/aws ec2 describe-images --image-ids ${ami_id}/$
        image_data = sh(script: script, returnStdout: true).trim()
        image_data = readJSON text: image_data
        return image_data["Images"][0]
    }
}

return this


