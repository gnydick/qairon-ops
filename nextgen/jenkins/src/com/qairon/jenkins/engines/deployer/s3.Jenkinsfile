package com.qairon.jenkins.engines.deployer

def doit(deployment_desc, service_id, service_desc, release_desc, deployment_target_desc, source_repo, source_repo_module) {
    node('helm-installer') {
        this.deploy(deployment_desc, service_id, service_desc, release_desc, deployment_target_desc, source_repo, source_repo_module)
    }
}


def get_release_artifacts(release_desc){
    container(name: 'qcli'){
        stage(name: 'get_release_artifacts'){
            response =  readJSON text: (sh(script: "qcli release get_field ${release_desc.id} release_artifacts", returnStdout: true).trim())
            return response
        }
    }
}


def deploy(deployment_desc, service_id, service_desc, release_desc, deployment_target_desc, source_repo, source_repo_module) {
    checkout scm
    def defaults = readJSON text: deployment_target_desc.defaults
    def spoke_profile = defaults.spoke_profile
    def deployment_target_defaults = utility.json_to_map(deployment_target_desc.defaults)
    def local_path = './output/'

    container(name: 'helm') {
        stage(name: 'Download artifact') {
            def source_file_path = "release/${utility.get_path_for_qairon_id(service_desc.id)}/${release_desc.build_num}/"
            source_repo_module.pull(source_repo, source_file_path, local_path)
        }
        stage(name: 'Deploy artifact to S3') {
            def s3_target_path = deployment_target_defaults.bucket + "/release/${utility.get_path_for_qairon_id(deployment_desc.id)}/"
            def command = $/
                    export AWS_PROFILE=${spoke_profile}
                    aws s3 sync --delete ${local_path} ${s3_target_path}
                /$
            sh script: command
        }
    }
}

return this
