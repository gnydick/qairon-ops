package com.qairon.jenkins.engines.baker

def doit(service_id, build_desc, deployment_desc, source_repo, source_repo_module, target_repos) {
    def bake_job_number = env.BUILD_NUMBER
    def temp_dir = deployment_desc.id.replaceAll(':', '_')

    node('default') {
        checkout scm
        this.collect_artifacts(deployment_desc)
    }

}


def collect_artifacts(deployment_desc,build_desc) {
    service_desc = readJSON text: (sh(script: "qcli service get ${build_desc.service_id}", returnStdout: true).trim())
    service_cfg = readJSON text: (sh(script: "qcli service get_field service_configs ${build_desc.service_id}", returnStdout: true).trim())

}



return this
