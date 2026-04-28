// "make" bake engine
// how it works:
// see the make build engine.
// baker_module.doit(service_id, build_desc, deployment_desc, source_repo, source_repo_module, target_repos)
library("utility_lib@${scm.branches[0].name}")

def doit(service_id, build_desc, deployment_desc, source_repo, source_repo_module, target_repos) {
    def uploaded_data
    def service_desc
    def job_number = env.BUILD_NUMBER

    node('default') {
        container(name: 'qcli') {
            service_desc = readJSON text: (sh(script: "qcli service get ${service_id}", returnStdout: true).trim())
        }
    }

    def service_defaults = readJSON text: service_desc.defaults
    def artifactory_creds = utility.get_artifactory_credentials()

    def job_timeout = 60 * 12 // 12 hours

    node("default") {
        timeout(job_timeout) {
            def vcs_vars = this.checkout(source_repo, source_repo_module, build_desc.vcs_ref)
            vcs_vars.env["GRADLE_USER_HOME"] = env.WORKSPACE
            writeFile(file: "gradle.properties", text: artifactory_creds)
            dir(vcs_vars.root_dir) {
                // export repo env variables so they can be used in the makefile
                withEnv(vcs_vars.env.collect { var -> "${var.key}=${var.value}" }) {
                    def target = service_id.replaceAll(':', '-')
                    this.bake(target, deployment_desc.defaults)
                    target_repos.each {
                        this.publish(deployment_desc, it.module, it.repo, job_number, "./output/")
                    }
                }
            }
        }
        this.record_bake(build_desc.id, job_number, deployment_desc)
    }
}

def checkout(source_repo, source_repo_module, branch_id) {
    stage("checkout") {
        def vcs_vars = source_repo_module.pull(source_repo, branch_id)
        return vcs_vars
    }
}

def bake(target, build_args) {
    // do this, otherwise null will end up as 'null' in the make command
    if (!build_args) {
        build_args = ''
    }
    container(name: 'qcli') {
        stage('run makefile') {
            cmd = $/
                make -f ./build/Makefile ${target} ${build_args}
            /$
            sh script: cmd
        }
    }
}

def publish(deployment_desc, target_repo_module, target_repo, bake_job_number, location_dir) {
    container(name: 'aws-cli') {-
        stage(name: 'publish') {
            def publishing_path = utility.get_path_for_qairon_id(deployment_desc.id)
            def target_file_path = "release/${publishing_path}/${bake_job_number}
            target_repo_module.push(target_repo, location_dir, target_file_path)
        }
    }
}

def record_bake(build_id, bake_job_number, deployment_desc) {
    container(name: 'qcli') {
        stage('record bake') {
            def release_id = sh(script: "qcli release create ${build_id} ${deployment_desc.id} $bake_job_number", returnStdout: true).trim()
            return release_id
        }
    }
}

return this
