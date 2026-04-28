package com.qairon.jenkins.engines.baker

def service_desc
def provider_desc
def release_namespace
def release_name

def doit(service_id, build_desc, deployment_desc, source_repo, source_repo_module, target_repos) {
    def bake_job_number = env.BUILD_NUMBER
    def temp_dir = deployment_desc.id.replaceAll(':', '_')

    node('helm-installer'){
        checkout scm
        this.bake_chart(build_desc, deployment_desc, bake_job_number, temp_dir)
        this.package_chart(build_desc, bake_job_number, temp_dir)

        target_repos.each{
    //     TODO: need to think through how we manage different output repos??????
            if (it.repo.type_id != 'helm'){
                throw new Exception("All target repo ids for this engine should be 'ecr' type;")
            }
            this.upload_chart(build_desc, deployment_desc, it['repo'], bake_job_number, temp_dir)
        }
        this.register_chart(build_desc, deployment_desc, bake_job_number, temp_dir)
    }
}

def bake_chart(build_desc, deployment_desc, bake_job_number, temp_dir) {
    def deployment_path = utility.get_path_for_qairon_id(deployment_desc.id)
    def service_path = utility.get_path_for_qairon_id(deployment_desc.service_id)
    def deployment_defaults = utility.json_to_map(deployment_desc.defaults)

    container(name: 'qcli') {
        stage('load_config') {
            service_desc = readJSON text: (sh(script: "qcli service get ${build_desc.service_id}", returnStdout: true).trim())
            release_namespace = deployment_defaults.containsKey("namespace") ? deployment_defaults.namespace : service_desc.stack_id.replaceAll('[^a-zA-Z0-9-]', '-')
            release_name = ("${service_desc.name}-${deployment_desc.tag}").replaceAll('[^a-zA-Z0-9-]', '-')
        }
    }
    container(name: 'helm') {
        stage(name: 'assemble_chart') {
            def command = $/
                    set -x

                    rm -rf $temp_dir
                    mkdir $temp_dir
                    rsync -var nextgen/helm/charts$/${service_path}/ $temp_dir$/${release_name}/
                    rsync -var nextgen/ops/deployments$/${deployment_path}/ $temp_dir$/${release_name}/
                /$
            sh script: command
        }
    }
    container(name: 'qcli') {
        stage(name: 'bake_chart') {
            dir(temp_dir + "/${release_name}") {
                sh script: $/qcli bake files "${deployment_desc.id}" "${build_desc.id}" $bake_job_number /$, returnStdout: true
            }
        }
    container(name: 'helm') {
        stage(name: 'test_chart') {
            sh script: $/ helm template $temp_dir$/${release_name} /$
            sh script: $/ helm lint $temp_dir$/${release_name} /$
         }
      }
    }

}


def package_chart(build_desc, bake_job_number, temp_dir) {
    container(name: 'helm') {
        stage(name: 'helm package') {
            dir(temp_dir) {
                def s3_helm_file_name = "${release_name}-${bake_job_number}.tgz"
                sh script: $/ helm package --version $bake_job_number ${release_name} /$
            }
        }
    }
}

def upload_chart(build_desc, deployment_desc, target_repo, bake_job_number, temp_dir) {
    container(name: 'helm') {
        stage(name: 'S3 upload') {
            dir(temp_dir) {
                def local_helm_file_name = "${service_desc.name}-${bake_job_number}.tgz"
                def s3_helm_file_name = "${release_name}-${bake_job_number}.tgz"
                sh script: $/ aws s3 cp $local_helm_file_name ${target_repo.url}$/${deployment_desc.id}$/${s3_helm_file_name} /$
            }
        }
    }
}


def register_chart(build_desc, deployment_desc, bake_job_number, temp_dir){
    container(name: 'qcli') {
        stage(name: 'register bake') {
            dir(temp_dir) {
                sh script: $/
                    qcli release create ${build_desc.id} ${deployment_desc.id} $bake_job_number
                    rm -rf $temp_dir
                /$
            }
        }
    }
}


return this
