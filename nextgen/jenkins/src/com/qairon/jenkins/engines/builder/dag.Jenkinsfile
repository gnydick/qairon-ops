library("utility_lib@${scm.branches[0].name}")

/*
dag.jenkinsfile build engine
Data-driven build orchestrator. Uses utility/dag.groovy to run jenkins jbos in parallel and manage job dependencies.
How it works:
    Service DSL specifies a dependency graph (DAG) (see utility/dag.groovy for details) and optional environment parameters.
    The graph can be inlined in the DSL or in a repo.
    build_args can be provided to modify the build targets.
    optionally sends slack notification, if specified in dependency graph

Service DSL details:
    service.defaults.build.engine = "dag"
    service.defaults.build.engine_parameters:
    engine_parameters.dag can be a JSON blob or a filename; if filename, then load JSON from the repo
    engine.parameters.dag = { "targets": [ ... ] }
    engine.parameters.dag = "astral-client/qairon-cicd/orchestrators/dev0.json"

build_args details:
    JSON formatted parameter. Supported values are:
    {
        "configuration": "dev"          // use this configuration from the dependency graph, see dag.groovy
         "target": "client-and-server"  // build this target (and its dependencies) from the graph instead of the whole graph
         "dag_branch": "DL+45372"       // if fetching graph from a repo, use this branch (otherwise use RELEASE_BRANCH)
    }
*/

def doit(service_desc, source_repo, source_repo_module, target_repos, build_args) {
    defaults = readJSON text: service_desc.defaults
    build_params = [:]
    if (params.BUILD_ARGS) {
        try {
            build_params = readJSON text: params.BUILD_ARGS
        } catch (e) {
            print("invalid json: ${params.BUILD_ARGS}")
            throw e
        }
    }

    def release_branch = source_repo_module.get_vcs_id(source_repo, params.RELEASE_BRANCH)
    def build_doc = defaults.build.engine_parameters.dag
    if (build_doc instanceof String) {
        build_doc = load_dag_from_repo(source_repo, source_repo_module, build_params.dag_branch ? build_params.dag_branch : release_branch, defaults)
    }
    def dag_engine
    try {
        dag_engine = load("${env.WORKSPACE}/nextgen/jenkins/src/com/qairon/jenkins/utility/dag.groovy")
        dag_engine.init(document: build_doc, release_branch:release_branch, build_params:build_params)
        notify(build_doc, dag_engine, "start")
        dag_engine.run(target: build_params.target)
        notify(build_doc, dag_engine, "success")
    } catch (e) {
        notify(build_doc, dag_engine, "failure")
        throw e
    }
}

def load_dag_from_repo(repo_desc, repo_module, branch, service_defaults) {
    def rtn
    stage("load_dag_from_repo") {
        assert(service_defaults.build.engine_parameters.jenkins_node)

        def dag_file = service_defaults.build.engine_parameters.dag
        if (service_defaults.build.engine_parameters.jenkins_node == 'default') {
            if (dag_file.endsWith('.yaml')) {
                rtn = readYaml(file: dag_file)
            } else {
                rtn = readJSON(file: dag_file)
            }
        } else {
            node(service_defaults.build.engine_parameters.jenkins_node) {
                // TODO: remove hardcoded container
                container("aws-cli") {
                    def repo_defaults = readJSON text: repo_desc.defaults
                    def credentials = utility.get_secret_string(repo_defaults.secret_id, 'text')
                    def vcs_vars = repo_module.pull(repo_desc, branch, credentials)
                    dir(vcs_vars.root_dir) {
                        if (dag_file.endsWith('.yaml')) {
                            rtn = readYaml(file: dag_file)
                        } else {
                            rtn = readJSON(file: dag_file)
                        }
                    }
                }
            }
        }
        print("load_dag_from_repo loaded ${dag_file} from ${branch}, has ${rtn.targets.size()} target(s)")
    }
    return rtn
}

def notify(doc, dag_engine, status) {
    if (doc && doc.notify) {
        def notification = dag_engine.get_notification(status)
        if (notification.channel && notification.message) {
            slackSend channel: notification.channel, message: notification.message
        }
    }
}

return this