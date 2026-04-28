package com.qairon.jenkins.engines.builder

def doit(service_desc, source_repo, source_repo_module, target_repo_maping, docker_opts) {
    def service_id = service_desc.id
    def image_tag = env.BUILD_NUMBER
    node('docker-builder') {
        this.checkout(source_repo_module, source_repo)
        this.get_gradle_creds()
        target_repo_maping.each {
            if (it.repo.type_id != 'ecr') {
                throw new Exception("All target repo ids for this engine should be 'ecr' type;")
            }
            this.docker_build_and_push(it.repo, it.module, image_tag, docker_opts)
        }
        this.record_build(service_id, image_tag)
    }
}

def checkout(source_repo_module, source_repo) {
    container(name: 'docker-builder') {
        stage(name: 'checkout') {
            scmVars = source_repo_module.pull(source_repo, params.RELEASE_BRANCH)
        }
    }
}

def get_gradle_creds() {
    container(name: 'docker-builder') {
        stage('get gradle credentials') {
            def query_artifactory_secret_cmd = $/
                        set +x
                        SECRET_ARN=$$(aws secretsmanager list-secrets --filter '{"Key": "name", "Values": ["artifactory-reader"]}'  | jq -r '.SecretList[]|select(.Name=="artifactory-reader")|.ARN')
                        SECRET_VALUE=$$(aws secretsmanager get-secret-value --secret-id $$SECRET_ARN --version-stage AWSCURRENT | jq -r .SecretString)
                        echo "$$SECRET_VALUE" > gradle.properties
                    /$
            sh script: query_artifactory_secret_cmd
        }
    }
}

def docker_build_and_push(target_repo, target_repo_module, image_tag, docker_opts) {
    container(name: 'docker-builder') {

        stage('build and push') {
            withCredentials([string(credentialsId: 'artifactory_user_token', variable: 'ART_BUILD_PASSWORD')]) {
                if (docker_opts == "") {
                    docker_opts = "."
                }
                print "docker_opts before: ${docker_opts}"
                print "contains key: " +  target_repo.containsKey('params')
                if (target_repo.containsKey('params')) {
                    if (target_repo.params.containsKey('docker_opts')) {
                        docker_opts = target_repo.params.docker_opts
                        print "docker_opts after: ${docker_opts}"
                    }
                }
    //          TODO: should we rewrite it to use docker module?
                def image = target_repo.url + ":" + image_tag
    //             TODO: init command should be inside repo module with provided configs to it;
                def command = $/
                        set +x
                        export ART_BUILD_PASSWORD=${ART_BUILD_PASSWORD}
                        set -x
                        export DOCKER_BUILDKIT=1
                        aws ecr get-login-password  | docker login --username AWS --password-stdin ${target_repo.url}
                        docker build -t $image --network=host ${docker_opts}
                        docker push $image
                        /$
                sh script: command
             }
        }
    }
}

def record_build(service_id, image_tag) {
    container(name: 'qcli') {
        stage('record build') {
            def result = sh(script: $/qcli build create $service_id ${image_tag} ${params.RELEASE_BRANCH}/$, returnStdout: true).trim()
        }
    }
}

return this
