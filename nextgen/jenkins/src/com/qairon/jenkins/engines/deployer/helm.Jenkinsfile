package com.qairon.jenkins.engines.deployer

def doit(deployment_desc, service_id, service_desc, release_desc, deployment_target_desc, source_repo, source_repo_module) {
    node('helm-installer') {
        this.install(deployment_desc, service_id, service_desc, release_desc, deployment_target_desc, source_repo, source_repo_module)
    }
}

def install(deployment_desc, service_id, service_desc, release_desc, deployment_target_desc, source_repo, source_repo_module) {
    checkout scm
    def defaults = readJSON text: deployment_target_desc.defaults
    def spoke_profile = defaults.spoke_profile
    def deployment_defaults = utility.json_to_map(deployment_desc.defaults)

    def release_namespace = deployment_defaults.containsKey("namespace") ? deployment_defaults.namespace : service_desc.stack_id.replaceAll('[^a-zA-Z0-9-]', '-')
    def release_name = ("${service_desc.name}-${deployment_desc.tag}").replaceAll('[^a-zA-Z0-9-]', '-')
    def s3_helm_file_name = "${release_name}-${release_desc.build_num}.tgz"
    def source_file_path = "${source_repo.url}/${release_desc.deployment_id}/${s3_helm_file_name}"
    container(name: 'helm') {
        stage(name: 'helm installations') {

            def command = $/
                aws s3 cp ${source_file_path} ${s3_helm_file_name}

                export AWS_PROFILE=${spoke_profile}

                aws eks update-kubeconfig --name $deployment_target_desc.name


                # do not fail if namespace does not exist
                set +e
                kubectl get namespace $release_namespace > /dev/null 2>&1
                RESULT=$?
                set -e
                # Creates namespace if it does not already exist
                if [[ "$$RESULT" != "0" ]]; then
                    kubectl create namespace $release_namespace
                fi


                helm upgrade --install --namespace ${release_namespace} ${release_name} .$/${s3_helm_file_name}
            /$

            sh script: command
        }
    }
}

return this
