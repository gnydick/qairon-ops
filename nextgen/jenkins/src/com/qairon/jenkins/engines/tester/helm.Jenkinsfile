package com.qairon.jenkins.engines.tester
library("utility_lib@${scm.branches[0].name}")

def doit(service_id, service_desc, deployment_desc, deployment_target_desc, source_repo, source_repo_module) {
    node('helm-installer') {
        this.test(service_id, service_desc, deployment_desc, deployment_target_desc, source_repo, source_repo_module)
    }
}

def test(service_id, service_desc, deployment_desc, deployment_target_desc, source_repo, source_repo_module) {
    def defaults = readJSON text: deployment_target_desc.defaults
    def spoke_profile = defaults.spoke_profile
    def deployment_defaults = utility.json_to_map(deployment_desc.defaults)
    def helm_namespace = utility.get_helm_namespace(service_desc, deployment_defaults)
    def helm_release_name = utility.get_helm_release_name(service_desc, deployment_desc)

    container(name: 'helm') {
        stage(name: 'helm test') {
            def command = $/                   
                    export AWS_PROFILE=${spoke_profile}
                    aws eks update-kubeconfig --name $deployment_target_desc.name                
                    helm test --namespace ${helm_namespace} ${helm_release_name}
                /$
            sh script: command
        }
    }
}

return this
