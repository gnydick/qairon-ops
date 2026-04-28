package com.qairon.jenkins.utility

library("utility_lib@${scm.branches[0].name}")
/*
dag.groovy

Run BBD jobs using a dependency graph.
See https://perforce.corp.imvu.com/files/astral_stream/DL/build/orchestration/qairon.json for a working example
Data structure definition:

document::
{
    "targets": { target, ... }
    "configurations": { configuration,... }
    "notify": { "success": slack_message_def, "failure": slack_message_def }
}

target::
target_name: [ target_parameters ]

target_name::
string

target_parameters::
"type": "build" | "bake" | "deploy" | "jenkins" | null
"service": "<qairon service id>"                // required for type == "build", optional otherwise
"build_args": string                            // optional for type == "build", ignored otherwise
"deployment": "<qairon deployment id>"          // required for type == "bake", optional for "deploy", ignored otherwise
"depends": [ target_name,... ]                  // optional
"deployment_check": "testflight" | "gamelift"   // for deployment nodes only, used to determine if the app is already deployed to TF or GL
"jenkins_job": jenkins_job_path                 // required for type == "jenkins", optional otherwise
"job_parameters": [ jenkins_job_parameter, ... ]  // optional for type == "jenkins", ignored otherwise
"skip": true | false                            // optional, true means always skip, false means don't skip even if there's a relevant build/release;
                                                // can be overridden by context variables

jenkins_job_path::
string                                          // e.g. "CICD/universal-build" or "Dev/test/my-jenkins-job"

jenkins_job_parameter::
{
    jenkins_parameter_name: jenkins_parameter_value
}

jenkins_parameter_name::
string

jenkins_parameter_value::
string | context_variable

context_variable::
"$context.services.<qairon service id>.build_id"     // will be populated during build
"$context.services.<qairon service id>.release_id"   // will be populated during bake

configuration::
configuration_name: { configuration_target }

configuration_name::
string

configuration_target::
target | universal_job_override | configuration_variable_block

// specify alternate universal jobs
// eg "universal-jobs": { "build": "Dev/mwebb/mwebb-universal-build-2" }
universal_job_override::
"univeral-jobs": { universal_job_override_block }

universal_job_override_block::
"build" | "bake" | "deploy" : jenkins_job_path

// variables to be used in string interpolation
configuration_variable_block::
"variables": dictionary

slack_message_def::
{
    "channel": string_to_interpolate
    "message": string_to_interpolate
}

string_to_interpolate::
string with variable interpolation, ex: "${env.JOB_NAME} - #${env.BUILD_NUMBER} Failure after ${context.BUILD_DURATION} <${env.BUILD_URL}|(Open)>"

string_interpolation_vars::
env.JOB_NAME
env.BUILD_NUMBER
env.BUILD_URL
context.BUILD_DURATION
context.RELEASE_BRANCH
context.$variable_defined_in_configuration_variable_block   // eg context.slack_channel if configuration has "variables": { "slack_channel": "#...." } for the current session

 */

import groovy.json.JsonOutput

// init_context:
// returns a map containing values used to populate parameters in the jenkins jobs launched by the DAG
// context is loaded first from the DAG's "configs" section, then overridden by values in build_params.context
// for example:
// if the configuration is "dev",
// context is initialized from dag.configs.dev
// and if build_params.context is present, those values are merged into the map
def init_context(configs, release_branch, build_params) {
    def context = [TIMEOUT:60 * 60 * 12] // 12 hour max timer on individual jobs
    // specify a specific environment to build for, using BUILD_ARGS
    if (build_params) {
        if (build_params.configuration && configs[build_params.configuration]) {
            context = merge_maps(context, configs[build_params.configuration])
            context['CONFIGURATION'] = build_params.configuration
        }
        if (build_params.target) {
            context['TARGET'] = build_params.target
        }
        if (build_params.context) {
            context = merge_maps(context, build_params.context)
        }
    }
    context['RELEASE_BRANCH'] = release_branch
    log("init_context: using context ${context}")
    return context
}

def merge_maps(lhs, rhs) {
    rhs.each { k, v ->
        lhs[k] = (lhs[k] instanceof Map ? merge_maps(lhs[k], v) : v)
    }
    return lhs
}

// add a node from the targets list to the DAG
// node.type:
//   build | bake | deploy | jenkins_job | NULL
// if null, the node is there to group other targets
def add_node(g, name, node) {
    g[name] = [name: name, type: node.type ? node.type : 'group', state: 'waiting']

    // build/bake/deploy nodes all need a service id
    // if the value is unspecified for bake/deploy, get it from the dependency
    if (node['service']) {
        g[name].service = node.service
    } else if (node['depends'] && ['bake', 'deploy'].contains(node.type)) {
        def match_node_type = node.type == 'bake' ? 'build' : 'bake'
        node.depends.each { dep_node ->
            if (g[dep_node] && g[dep_node].type == match_node_type) {
                g[name].service = g[node.depends[0]].service
            }
        }
    }

    if (node['depends']) {
        g[name].depends = [:]
        node['depends'].each { dep_node ->
            // store dependencies as a dict instead of list;
            // makes it easier to manage them when the dependency is removed
            g[name].depends[dep_node] = dep_node
        }
    }

    if (node.containsKey('skip')) {
        g[name].skip = node.skip
    }

    if (node.type == 'build' && node.build_args) {
        g[name].build_args = node.build_args
    }

    if (node.type == 'bake' || node.type == 'deploy') {
        g[name].deployment = node.deployment
    }

    if (node.type == "deploy" && node.deployment_check) {
        g[name].deployment_check = node.deployment_check
    }

    if (node.type == 'jenkins') {
        g[name].jenkins_job = node.jenkins_job
    }
    g[name].job_parameters = node.job_parameters

    log("add_node: added ${g[name]}")
}

def parse_dag(dag, target = null) {
    log("parse_dag ${dag}")
    def graph = [:]
    dag.each { name, node ->
        add_node(graph, name, node)
    }
    if (target) {
        graph = this.prune(graph, target)
    }
    return graph
}

def get_deps(g, root_node_name, from_node_name) {
    deps = []
    if (g[from_node_name]['depends']) {
        g[from_node_name].depends.each { dep_name, dep_node ->
            if (dep_name == root_node_name) {
                throw new Exception("circular dependency detected: ${from_node_name} to ${root_node_name}")
            }
            deps += dep_name
            deps += get_deps(g, root_node_name, dep_name)
        }
    }
    return deps
}

def prune(g, from_node_name) {
    log("prune: starting from ${from_node_name}")
    keeps = [from_node_name]
    keeps += get_deps(g, from_node_name, from_node_name)
    new_graph = [:]
    g.each { name, node ->
        if (keeps.contains(name)) {
            new_graph[name] = node
        } else {
            log("prune: removing ${name}")
        }
    }
    log("prune: keeping these nodes: ${keeps}")
    return new_graph
}

// Somewhat of a WIP
// As the DAG is being processed, some jobs have side-effects like creating a build.
// These side-effects can be registered in the context object (see update_context),
// for use in subsequent jobs (specifically, in non build/bake/deploy jobs which need
// parameters that aren't available until after BBD steps are run).
// The variable_name parameter is an index into the context dictionary.
// variable_name syntax:
// $context.<group>.<index>.<property>
// currently, "group" must be "services", and the "index" must be a service that's present in the DAG.
// e.g.
// $context.services.qairon-astral-windows-editor.build_id
// $context.services.qairon-astral-windows-editor.release_id
def get_context_var(context, variable_name) {
    def val
    def index_parts = variable_name.tokenize('.')
    if (index_parts[1] == 'services') {
        val = context.outputs[index_parts[2]][index_parts[3]]
        log("get_context_var: return ${val} for ${variable_name}")
    }
    return val
}

// universal build takes
// SERVICE - value from node.service
// RELEASE_BRANCH - value from context
// optional BUILD_ARGS - value from node.build_args, or set during apply_context
// when build is done, context.outputs.{service}.build_id gets populated
def get_universal_build_job_params(node, context) {
    def job_parameters = [:]
    job_parameters['SERVICE'] = node.service
    job_parameters['RELEASE_BRANCH'] = context.RELEASE_BRANCH
    job_parameters['BUILD_ARGS'] = node.build_args
    return job_parameters
}

// universal bake takes
// SERVICE - value from node.service
// BUILDS - value from context which is updated when build() finishes
// DEPLOYMENT - value from node.deployment
// when bake is done, context.outputs.{service}.release_id gets populated
def get_universal_bake_job_params(node, context) {
    def job_parameters = [:]
    job_parameters['SERVICES'] = node.service
    job_parameters['BUILDS'] = context.outputs[node.service].build_id
    job_parameters['DEPLOYMENT'] = node.deployment
    return job_parameters
}

// universal deploy takes
// SERVICE - value from node.depends[0].service
// DEPLOYMENT - value from
// RELEASE - value from context which is updated when build() finishes
// no context is updated
def get_universal_deploy_job_params(node, context) {
    def job_parameters = [:]
    job_parameters['SERVICES'] = node.service
    job_parameters['DEPLOYMENT'] = node.deployment
    job_parameters['RELEASE'] = context.outputs[node.service].release_id
    return job_parameters
}

def get_generic_job_params(node, context) {
    log("get_generic_job_params(${node}, ${context})")
    def job_parameters = [:]
    if (node.job_parameters) {
        node.job_parameters.each { param_name, param_value ->
            if (param_value.startsWith('$context')) {
                param_value = get_context_var(context, param_value)
            }
            log("get_generic_job_params: added param ${param_name} ${param_value}")
            job_parameters[param_name] = param_value
        }
    }
    log("get_generic_job_params: returning parameters: ${job_parameters}")
    return job_parameters
}

// return the jenkins job name (usually CICD/universal-build etc) with some exceptions:
// - let the context object overwrite the usual job name on a per-node basis
// - if the job type is "jenkins", the node must specify the job name
def get_jenkins_job_name(node, context) {
    if (context[node.name] && context[node.name]['jenkins-job']) {
        return context[node.name].jenkins_job
    } else if (context['universal-jobs'] && context['universal-jobs'][node.type]) {
        return context['universal-jobs'][node.type]
    } else if (node.type == "jenkins") {
        return node.jenkins_job
    } else {
        return "CICD/universal-${node.type}"
    }
}

def get_jenkins_job(g, node_name, context) {
    log("get_jenkins_job: ${node_name}")
    def job_params = []
    def node = g[node_name]
    def job_name = get_jenkins_job_name(node, context)
    if (node.type == 'build') {
        job_params = get_universal_build_job_params(node, context)
    } else if (node.type == 'bake') {
        job_params = get_universal_bake_job_params(node, context)
    } else if (node.type == 'deploy') {
        job_params = get_universal_deploy_job_params(node, context)
    } else if (node.type == 'jenkins') {
        job_params = get_generic_job_params(node, context)
    }
    job_params['JOB_PARAMETERS'] = JsonOutput.toJson(get_generic_job_params(node,context))
    log("get_jenkins_job: ${node_name} returns ${job_name} ${job_params}")
    return [name: job_name, parameters: job_params]
}

// after a job has completed, update the context with the job's output value
def update_context(g, node_name, context) {
    log("update_context: ${node_name} ${g[node_name]}")
    n = g[node_name]

    if (!context['outputs']) {
        context['outputs'] = [:]
    }

    if (['build', 'bake', 'deploy'].contains(n.type)) {
        if (!context.outputs[n.service]) {
            context.outputs[n.service] = [:]
        }
    }

    if (n.type == 'build') {
        def build_id
        node('default') {
            container('qcli') {
                build_id = utility.get_qairon_build(n.service, utility.get_input_repo_for_service(n.service).type, context.RELEASE_BRANCH)
            }
        }
        context.outputs[n.service].build_id = build_id
        log("update_context: added build for ${n.service} build id ${build_id}")
    } else if (n.type == 'bake') {
        def release_id
        node('default') {
            container('qcli') {
                release_id = utility.get_qairon_release(context.outputs[n.service].build_id, n.deployment)
            }
        }
        log("update_context: added release for ${n.service} release id ${release_id}")
        context.outputs[n.service].release_id = release_id
        // this is an optimization so the deploy step doesn't need to query qairon again
        log("update_context: added deployment for ${n.service} deployment ${n.deployment}")
        context.outputs[n.service].deployment = n.deployment
    }
}

// remove dependencies on nodes that no longer exist in the DAG and return any nodes that no longer have dependencies
def remove_dead_leaves(graph, leaves) {
    leaves.each { leaf ->
        graph.remove(leaf)
    }

    graph.each { name, node ->
        if (node['depends'] && node.depends.size() > 0) {
            def dependencies_to_remove = []
            node.depends.each { dep_node_name, dep_val ->
                if (!graph[dep_node_name]) {
                    dependencies_to_remove += dep_node_name
                }
            }
            dependencies_to_remove.each {
                log("remove_dead_leaves: removing dependency on ${it} from ${name}")
                node.depends.remove(it)
            }
        }
    }
    return graph
}

def find_leaves(graph) {
    def leaves = []
    graph.each { name, node ->
        log("find_leaves: ${name} (${node.state}) has ${node.depends ? node.depends.size() : 0} unmet dependencies")
        if (node.state == 'waiting' && (!node['depends'] || node.depends.size() == 0)) {
            leaves += name
        }
    }
    return leaves
}

// start jobs for the nodes that have no dependencies remaining
def start_builds(graph, context, jenkins) {
    def leaves = find_leaves(graph)
    log("start_jobs: preparing to run these jobs: ${leaves}")

    def dead_leaves = []
    def newly_started = []
    leaves.each { leaf->
        if (graph[leaf].skip && !context['FORCE']) {
            log("start_jobs: skipping ${leaf}")
            dead_leaves.add(leaf)
        } else if (graph[leaf].type == 'group') {
            log("start_jobs: no jenkins job to run for group node ${leaf}")
            dead_leaves.add(leaf)
        } else {
            def job = get_jenkins_job(graph, leaf, context)
            def queue_id = jenkins.build(name: leaf, job_name: job.name, parameters: job.parameters)
            if (queue_id) {
                graph[leaf].state = 'running'
                newly_started.add(leaf)
                log("start_jobs: started build for ${leaf}, job: ${job.name}, queue id: ${queue_id}")
            } else {
                throw new IllegalArgumentException("failed to start build for ${leaf}, job: ${job.name}")
            }
        }
    }

    if (dead_leaves.size()) {
        graph = remove_dead_leaves(graph, dead_leaves)
    }

    log("start_jobs: started builds for: ${newly_started}")
    return graph
}

// update DAG with specific values from context.
def apply_context(graph, context) {
    // first pass - for each node (target) in the graph, copy settings for that node from the context
    graph.each { name, node ->
        if (context[name]) {
            context[name].each { k, v ->
                // only copy specific values for know job types (bbd)
                // build_args: is passed to universal-build for this target
                // deployment: is passed to universal-bake / universal deploy for this target
                // skip: if true, skip running the job for this target. if false, always run the job even if a build (e.g.) is available
                if (['build_args', 'deployment', 'skip'].contains(k)) {
                    node[k] = v
                } else if ('job_parameters' == k) {
                    v.each { param_name, param_value ->
                        node[k][param_name] = param_value
                    }
                } else {
                    log("unsupported context variable for node ${name}: ${k}")
                }
            }
        }
    }

    // second pass - copy deployment values from bake nodes to their deploy nodes
    graph.each { name, node ->
        if (node.type == 'deploy') {
            node.depends.each { k, v ->
                if (graph[k].type == 'bake') {
                    log("apply_context: copy deployment for ${name} from ${k} : ${graph[k].deployment}")
                    node.deployment = graph[k].deployment
                }
            }
        }
    }

    return graph
}

// TODO add rules as necessary
def validate(graph) {
    def referenced_services = [:]
    graph.each { name, node ->
        // BBD nodes must specify a service
        if (['build', 'bake', 'deploy'].contains(node.type)) {
            assert node.service
            referenced_services[node.service] = true
        }
        // bake/deploy nodes must specify a deployment
        if (['bake', 'deploy'].contains(node.type)) {
            assert node.deployment : "node ${name} must specify deployment"
        }
        // correctness check for jenkins jobs which use context variables
        if (node.type == 'jenkins') {
            if (node.job_parameters) {
                node.job_parameters.each { param_name, param_val ->
                    if (param_val.startsWith('$context')) {
                        def parts = param_val.tokenize('.')
                        assert parts[0] == '$context': "invalid context variable prefix: ${parts[0]}"
                        assert parts[1] == 'services': "invalid context variable group: ${parts[1]}"
                        assert referenced_services[parts[2]]: "invalid context variable index: ${parts[2]}"
                    }
                }
            }
        }
    }
}

// update the context with any builds and release IDs that already exist for the RELEASE_BRANCH, so we can skip unnecessary builds/bakes/releases
def sync_context(g, context) {
    def deployment_target_ids = [:]
    def build_records = [:]
    def release_records = [:]
    stage('sync context') {
        node('default') {
            container('qcli') {
                g.each { name, node ->
                    // look for existing builds, unless the node already has a 'skip' value: true to always skip, false to never skip.
                    if (node.type == 'build') {
                        if (!node.containsKey('skip')) {
                            def build = utility.get_qairon_build_record(node.service, utility.get_input_repo_for_service(node.service).type, context.RELEASE_BRANCH)
                            if (build) {
                                log("sync_context: found build ${build.id} for ${node.service} at ${context.RELEASE_BRANCH}")
                                node.skip = true
                                if (!context['outputs']) {
                                    context['outputs'] = [:]
                                }
                                if (!context.outputs[node.service]) {
                                    context.outputs[node.service] = [:]
                                }
                                context.outputs[node.service].build_id = build.id
                                build_records[node.service] = build
                            } else {
                                log("sync_context: no existing build for ${node.service} at ${context.RELEASE_BRANCH}")
                            }
                        } else {
                            log("sync_context: skip value ${node.skip} set in DAG for ${node.service} at ${context.RELEASE_BRANCH}")
                        }
                    }
                }

                // got to do builds first, to populate context with all the build_ids
                g.each { name, node ->
                    if (node.type == 'bake' && context['outputs'] && context.outputs[node.service] && context.outputs[node.service]['build_id']) {
                        def release = utility.get_qairon_release_record(context.outputs[node.service].build_id, node.deployment)
                        if (release) {
                            log("sync_context: found release ${release.id} for build ${context.outputs[node.service].build_id} of ${node.service} on ${node.deployment}")
                            node.skip = true
                            if (!context['outputs']) {
                                context['outputs'] = [:]
                            }
                            if (!context.outputs[node.service]) {
                                context.outputs[node.service] = [:]
                            }
                            context.outputs[node.service].release_id = release.id
                            context.outputs[node.service].deployment = node.deployment
                            release_records[node.service] = release
                        } else {
                            log("sync_context: no existing release for ${node.service} at ${context.RELEASE_BRANCH}")
                        }
                    } else if (node.type == 'deploy' && node.deployment_check) {
                        // while we're on the qcli node, get the deployment_target_ids
                        deployment_target_ids[node.deployment] = get_deployment_target_id(node.deployment)
                    }
                }
            }
        }

        // if any deploy nodes have a deployment_check function, run those now
        g.each { name, node ->
            if (node.type == 'deploy' && node.deployment_check && build_records && build_records[node.service]) {
                node.skip = run_deployment_check(node, deployment_target_ids, build_records, release_records, context)
            }
        }
    }
}

// compare internal job queue to jenkins to find jobs that have finished,
// then update the remaining job graph
def wait_for_builds(Map graph, context, int timeout, jenkins) {
    log("wait_for_builds: DAG size: ${graph.size()}")
    if (!jenkins.is_empty()) {
        def sleep_duration = 0
        def sleep_increment = 30 // seconds
        log("wait_for_builds: checking build status")
        def build_status = jenkins.check_build_status()
        while (!build_status.newly_completed.size() &&
               !build_status.newly_failed.size() &&
               sleep_duration < timeout) {
            sleep(sleep_increment)
            sleep_duration += sleep_increment
            log("wait_for_builds: checking build status, been waiting for ${sleep_duration}s")
            build_status = jenkins.check_build_status()
        }
        if (build_status.newly_failed.size()) {
            log("wait_for_builds: build failed: ${build_status}")
            throw new Exception("wait_for_builds: build failed, exiting")
        } else if (build_status.newly_completed.size()) {
            log("wait_for_builds: ${build_status.newly_completed.size()} builds completed")
            build_status.newly_completed.each {
                update_context(graph, it, context)
            }
            graph = remove_dead_leaves(graph, build_status.newly_completed)
        } else {
            log(graph)
            throw new Exception("wait_for_builds timed out after ${sleep_duration} seconds")
        }
    }
    return graph
}

def execute(graph, context, jenkins) {
    log("execute context: ${context}")
    def nodes_remaining = graph.size()
    while (nodes_remaining > 0) {
        log("execute DAG: ${nodes_remaining} nodes remaining")
        graph = start_builds(graph, context, jenkins)
        graph = wait_for_builds(graph, context, context['TIMEOUT'], jenkins)
        if (graph.size() == nodes_remaining) {
            log(graph)
            throw new Exception("execute: graph not empty but no builds were started")
        }
        nodes_remaining = graph.size()
        log("execute DAG: ${nodes_remaining} nodes remaining after processing loop")
    }
}

def log(str) {
    println("DAG: ${str}")
}

// def summary = "${env.JOB_NAME} - #${env.BUILD_NUMBER} Failure after ${currentBuild.durationString.minus(' and counting')} <${env.BUILD_URL}|(Open)>"
def interpolate(message, context) {
    def template_engine = new groovy.text.SimpleTemplateEngine()
    context['BUILD_DURATION'] = currentBuild.durationString.minus(' and counting')
    def binding = [context: context, env: env]
    def str
    try {
        str = template_engine.createTemplate(message).make(binding).toString()
    } catch (e) {
        log("error interpolating string: ${e}")
    }
    return str
}

def get_deployment_target_id(deployment_id) {
    def rec = readJSON text: (sh(script: "curl -sS ${QAIRON_ENDPOINT}/api/rest/v1/deployment/${deployment_id} ", returnStdout: true).trim())
    return rec.deployment_target_id
}

def run_deployment_check(node, deployment_target_ids, build_records, release_records, context) {
    def rtn = false
    if (node.deployment_check == "gamelift") {
        rtn = utility.gamelift_alias_exists(deployment_target_ids[node.deployment], context.RELEASE_BRANCH, build_records[node.service])
    } else if (node.deployment_check == "testflight" && release_records[node.service]) {
        rtn = utility.testflight_version_exists(deployment_target_ids[node.deployment], context.RELEASE_BRANCH, release_records[node.service])
    }
    log("run_deployment_check ${node.deployment_check} returns ${rtn}")
    return rtn
}

def init(Map params) {
    this._document = params.document
    this._context = init_context(params.document.configurations, params.release_branch, params.build_params)
}

// params:
// graph: the targets graph
// target: deletes all nodes not involved in building this target
// configurations:
def run(Map params) {
    def graph = this.parse_dag(this._document.targets, params.target)
    def jenkins = load("${env.WORKSPACE}/nextgen/jenkins/src/com/qairon/jenkins/utility/jenkins_builds.groovy")
    jenkins.init(cancelOnError:true)
    graph = apply_context(graph, this._context)
    validate(graph)
    sync_context(graph, this._context)
    execute(graph, this._context, jenkins)
}

// params:
//   status: string (success / failure / start)
def get_notification(status) {
    def rtn = [:]
    if (this._document.notify && this._document.notify.containsKey(status)) {
        rtn.channel = interpolate(this._document.notify[status].channel, this._context)
        rtn.message = interpolate(this._document.notify[status].message, this._context)
    }
    return rtn
}

this._context = [:]
this._document = [:]
return this