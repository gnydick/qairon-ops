// "register" build engine
// record the build with qairon - the service id, release_branch, and build_args are all added to a new qairon build record.
// used in the ios client build + bake process, where the compilation step is actually in the 'bake' engine.
def doit(service_desc, source_repo, source_repo_module, target_repos, build_args) {
    container(name: 'qcli') {
        def build_args_param = ''
        if (params.BUILD_ARGS) {
            build_args_param = "-d ${params.BUILD_ARGS}"
        }
        sh(script: $/qcli build create ${build_args_param} ${service_desc.id} ${env.BUILD_NUMBER} ${params.RELEASE_BRANCH}/$, returnStdout: true).trim()
    }
}

return this