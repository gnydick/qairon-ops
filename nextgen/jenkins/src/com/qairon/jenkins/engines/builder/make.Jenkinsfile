// "make" engine
// how it works:
// - service_id is used as the argument to the Makefile, e.g. make -f qairon-astral-something
// - makefile is always located at ./build/Makefile
// - makefile produces any number of artifacts. The single name specified in service.artifact_name is not significant.
// - makefile puts the artifacts in ./output/<subfolders>, one artifact per subfolder.
// - artifact is pushed to the repo using the standard naming convention:
//   s3://<bucket>/<app>/<stack>/<service>/<artifact_name>_<build_number>.<artifact_sufix>
// - parameters can be passed to the makefile via the BUILD_ARGS field:
//   - for example, want to pass down CFLAGS,RUN_UAT_FLAGS, and server_environment variables?
//      enter "CFLAGS=-g RUN_UAT_FLAGS=-clean server_environment=int2" in build_args field in form
//   - BUILD_ARGS will be passed as a parameter to make, eg make -f build/Makefile CFLAGS=-g RUN_UAT_FLAGS=-clean server_environment=int2
library("utility_lib@${scm.branches[0].name}")

def doit(service_desc, source_repo, source_repo_module, target_repos, build_args) {
    def service_id = service_desc.id
    def service_defaults = readJSON text: service_desc.defaults
    def vcs_ref
    def uploaded_data

    def builder_node = this.get_builder_node(service_defaults)
    def artifactory_creds = utility.get_artifactory_credentials()
    def job_timeout = 60 * 12 // 12 hours

    if (service_defaults.build.engine_parameters.timeout) {
        job_timeout = service_defaults.build.engine_parameters.timeout
    }

    node(builder_node) {
        timeout(job_timeout) {
            def vcs_vars = this.checkout(source_repo, source_repo_module, params.RELEASE_BRANCH)
            vcs_vars.env["GRADLE_USER_HOME"] = env.WORKSPACE
            writeFile(file: "gradle.properties", text: artifactory_creds)
            dir(vcs_vars.root_dir) {
                // export repo variables so they can be used in the makefile
                withEnv(vcs_vars.env.collect { var -> "${var.key}=${var.value}" }) {
                    def target = service_id.replaceAll(':', '-')
                    this.build(target, build_args)
                    uploaded_data = utility.upload_make_engine_artifacts('build', service_id, '', env.BUILD_NUMBER, target_repos)
                    vcs_ref = this.get_vcs_ref()
                }
            }
        }
    }

    // don't record a build if it produced no artifacts
    if (uploaded_data.size()) {
        container(name: 'qcli') {
            def build_id = this.record_build(service_id, env.BUILD_NUMBER, vcs_ref)
        }
    }
}

def checkout(source_repo, source_repo_module, branch_id) {
    stage("checkout") {
        def source_repo_defaults = readJSON text: source_repo.defaults
        def credentials = utility.get_secret_string(source_repo_defaults.secret_id)
        def vcs_vars = source_repo_module.pull(source_repo, branch_id, credentials)
        return vcs_vars
    }
}

def build(target, build_args) {
    stage('run makefile') {
        cmd = $/
            make -f ./build/Makefile ${target} ${build_args}
        /$
        sh script: cmd
    }
}

def get_vcs_ref() {
    def vcs_ref = sh(script: $/make -f ./build/Makefile get_vcf_ref /$, returnStdout: true).trim()
    return vcs_ref
}

def record_build(service_id, build_number, vcs_ref) {
    stage('record build') {
        def result = sh(script: $/qcli build create ${service_id} ${build_number} ${vcs_ref}/$, returnStdout: true).trim()
        print("qcli build create result: ${result}")
        return result
    }
}


def get_builder_node(service_defaults) {
    def engine_parameters = service_defaults.build.engine_parameters
    def jenkins_node
    if (engine_parameters && engine_parameters.jenkins_node) {
        jenkins_node = engine_parameters.jenkins_node
    } else {
        throw new Exception("No 'jenkins_node' parameter were found in ${service_defaults.id}")
    }
    return jenkins_node
}

return this
