package com.qairon.jenkins.engines.builder

def artifacts_list
def artifact_subpath

def doit(service_desc, source_repo, source_repo_module, target_repo_mapping, build_args) {
    def service_id = service_desc.id
    def image_tag = env.BUILD_NUMBER
    node('sbt') {
        this.checkout(source_repo_module, source_repo)
        target_repo_mapping.each {
            this.sbt_build(it.repo, it.module, image_tag, build_args)
            this.upload_artifact(service_desc, it.module, it.repo)
        }
        this.record_build(service_id, build_id)
    }
}

def checkout(source_repo_module, source_repo) {
    container(name: 'sbt') {
        stage(name: 'checkout') {
            scmVars = source_repo_module.pull(source_repo, params.RELEASE_BRANCH)
        }
    }
}


def sbt_build(target_repo, target_repo_module, image_tag, build_args) {
    container(name: 'sbt') {
        stage('sbt build') {
             if (build_args == "") {
                    build_args = "."
             }
            def command = $/
                     cd ${build_args}
                     sbt clean
                     sbt assembly
                        /$
            sh script: command

        }
    }
}

def upload_artifact(service_desc, target_repo_module, target_repo) {
    container(name: 'aws-cli') {
        defaults = readJSON text: service_desc.defaults
        artifacts_list = readJSON text: service_desc.artifact_name
        artifact_subpath = utility.get_path_for_qairon_id(service_desc.id)
        def commands = artifacts_list.collect { item ->
            target_file_path = "build/${artifact_subpath}/${build_number}/"
            target_repo_module.push(target_repo, item, target_file_path)
        }
    }
}

def record_build(service_id, build_id) {
    container(name: 'qcli') {
        stage('record build') {
            def result = sh(script: $/qcli build create $service_id ${build_id} ${params.RELEASE_BRANCH}/$, returnStdout: true).trim()
        }
    }
}

return this
