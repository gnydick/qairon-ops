// Run this manually from the Jenkins console. It builds, bakes, deploys, and tests a single service. An example would
// be qaironapp:services:content-manager. You must pass in all parameters required for all of the BBD steps: service,
// release branch, build args, deployment.

library("utility_lib@${scm.branches[0].name}")

import groovy.json.JsonOutput

def get_service_selection_parameter() {
    return [
        $class      : 'ChoiceParameter',
        choiceType  : 'PT_SINGLE_SELECT',
        description : 'Select the Service from the Dropdown List',
        filterLength: 3,
        filterable  : true,
        name        : 'SERVICE',
        script      : [
            $class: 'GroovyScript',
            script: [
                classpath: [],
                sandbox  : false,
                script   : $/
import jenkins.model.Jenkins

import java.util.logging.Level; import java.util.logging.Logger;

def logger = Logger.getLogger("org.biouno.unochoice.AbstractUnoChoiceParameter");
def iter=1

def envVars = Jenkins.instance.getGlobalNodeProperties()[0].getEnvVars()
def QAIRON_ENDPOINT=envVars['QAIRON_ENDPOINT']
import groovy.json.JsonSlurper
def get_rows
List<String> resultArray = new ArrayList<String>()
try {
    get_rows = { url ->
        HttpURLConnection connection = new URL(url).openConnection()
        connection.setRequestProperty("Accept", "application/vnd.api+json");
        connection.connect()
        if (connection.responseCode == 200) {
            jsonSlurper = new JsonSlurper()
            // get the JSON response
            inStream = connection.inputStream
            response = jsonSlurper.parse(inStream)
            links = response.links
            services = response.data
            logger.info("iter: " + iter);
            logger.info(services.toString());
            println(services)
            services.each { service -> resultArray.add(service.id) }

            if ('next' in links) {
                iter++
                connection.disconnect()
                logger.info("going in for: " + links['next']);
                get_rows.trampoline(links['next'])
            }
        } else {
            print connection.responseCode + ": " + connection.inputStream.text
        }
    }
} catch (e) {
    print(e)
}
get_rows = get_rows.trampoline()

get_rows(QAIRON_ENDPOINT + "/api/qcli/v1/service?page[size]=50")
return resultArray
/$
            ]
        ]
    ]
}

def get_deployment_selection_parameter() {
    return [
        $class              : 'CascadeChoiceParameter',
        referencedParameters: 'SERVICE',
        choiceType          : 'PT_SINGLE_SELECT',
        description         : 'Select the Deployments from the Dropdown List',
        filterLength        : 3,
        filterable          : true,
        name                : 'DEPLOYMENT',
        script              : [
            $class: 'GroovyScript',
            script: [
                classpath: [],
                sandbox  : false,
                script   : $/
package lib.qairon


import jenkins.model.Jenkins

import java.util.logging.Level;
import java.util.logging.Logger;

def logger = Logger.getLogger("org.biouno.unochoice.AbstractUnoChoiceParameter");
def iter=1

def envVars = Jenkins.instance.getGlobalNodeProperties()[0].getEnvVars()
def QAIRON_ENDPOINT=envVars['QAIRON_ENDPOINT']
import groovy.json.JsonSlurper
def get_rows
List<String> resultArray = new ArrayList<String>()
try {
    get_rows = { url ->
        HttpURLConnection connection = new URL(url).openConnection()
        connection.setRequestProperty("Accept", "application/vnd.api+json");
        connection.connect()
        if (connection.responseCode == 200) {
            jsonSlurper = new JsonSlurper()
            // get the JSON response
            inStream = connection.inputStream
            response = jsonSlurper.parse(inStream)
            links = response.links
            deployments = response.data
            logger.info("iter: " + iter);
            logger.info(deployments.toString());
            println(deployments)
            deployments.each { deployment -> resultArray.add(deployment.id) }

            if ('next' in links) {
                iter++
                connection.disconnect()
                logger.info("going in for: " + links['next']);
                get_rows.trampoline(links['next'])
            }
        } else {
            print connection.responseCode + ": " + connection.inputStream.text
        }
    }
} catch (e) {
    print(e)
}
get_rows = get_rows.trampoline()

get_rows(QAIRON_ENDPOINT + "/api/qcli/v1/service/" + SERVICE + "/deployments?page[size]=50")
return resultArray
/$
            ]
        ]
    ]
}

def get_deployments_for_service(service_id, stack_config_id, deployment_target_bin_id) {
    def deployments = []
    def stack_config
    container('qcli') {
        stack_config = readJSON text: (sh(script: "qcli stack_config get ${stack_config_id}", returnStdout: true).trim())
    }
    def stack_bin_map = readJSON text: stack_config.config
    if (stack_bin_map.containsKey(deployment_target_bin_id)) {
        stack_bin_map[deployment_target_bin_id].each { bin ->
            def deployment_list = utility.get_deployments_for_bin(bin, service_id)
            if (deployment_list && deployment_list.size() == 1) {
                deployments.add(deployment_list[0].id)
            }
        }
    }
    return deployments
}

properties([
    parameters([
        get_service_selection_parameter(),
        string(name: 'RELEASE_BRANCH', defaultValue: '', description: 'use "tags/vX.Y.Z" for releases. branches that are not tags do not get published to the automation framework', trim: true),
        string(name: 'BUILD_ARGS', defaultValue: '', description: 'Optional field for using specific build option without commiting it to source code. Ex. like debug, test, exprmt, optimized; this option will be described inside source repo', trim: true),
        get_deployment_selection_parameter(),
        booleanParam(name: 'FORCE_BUILD', description: 'Rebuild even if a build already exists for the branch', defaultValue: false),
        booleanParam(name: 'ALWAYS_ROLL_BACK', description: 'Roll back the deployment after testing (even if it succeeded), because this is just a test build.', defaultValue: false),
        string(name: 'BUILD_JOB_NAME', defaultValue: 'CICD/universal-build', description: 'The name of the universal build job'),
        string(name: 'BAKE_JOB_NAME', defaultValue: 'CICD/universal-bake', description: 'The name of the universal bake job'),
        string(name: 'DEPLOY_JOB_NAME', defaultValue: 'CICD/universal-deploy', description: 'The name of the universal deploy job'),
        string(name: 'TEST_JOB_NAME', defaultValue: 'CICD/universal-test', description: 'The name of the universal test job'),
        string(name: 'STACK_TEST_JOB_NAME', defaultValue: 'CICD/universal-test-stack', description: 'The name of the universal stack test job'),
        string(name: 'ROLLBACK_JOB_NAME', defaultValue: 'CICD/service-rollback', description: 'The name of the service rollback job'),
        string(name: 'STACK_TEST_CONFIG', defaultValue: 'qaironapp:services:stack_services_set:integration-test-stack:default', description: 'stack config id, should list all services to test, passed into universal-test-stack'),
        string(name: 'STACK_PROMOTION_CONFIG', defaultValue: 'qaironapp:services:stack_deployment_target_bin_map:service_promotion_targets:default', description: 'stack config id, maps lower environments to higher ones'),
        string(name: 'SLACK_CHANNEL', defaultValue: '#jnkns_int_tests', description: 'Send results to this channel'),
    ])
])

def send_to_slack(heading, rolled_back = false) {
    def msg = """
${heading}: `${env.JOB_NAME}` #${env.BUILD_NUMBER}
service: `${params.SERVICE}`
branch: `${params.RELEASE_BRANCH}`
deployment: `${params.DEPLOYMENT}`
<${env.BUILD_URL}console|Watch build console output> <!here>
"""
    if (rolled_back) {
        msg += "\nRolled back to previous version"
    }
    slackSend channel: params.SLACK_CHANNEL, message: msg
}

node('default') {
    stage('build bake deploy test') {
        currentBuild.description = "${params.SERVICE} ${params.RELEASE_BRANCH}"

        def roll_back = params.ALWAYS_ROLL_BACK
        def job_failed = false
        def deployed = false
        def rolled_back = false
        def service_desc, deployment_desc, release_id, repos

        try {
            container('qcli') {
                service_desc = readJSON text: (sh(script: "qcli service get ${params.SERVICE}", returnStdout: true).trim())
                repos = readJSON text: (sh(script: "qcli service get_field ${params.SERVICE} repos", returnStdout: true).trim())
                deployment_desc = readJSON text: (sh(script: "qcli deployment get ${params.DEPLOYMENT}", returnStdout: true).trim())
            }
        } catch (err) {
            send_to_slack("FAILURE :twitching:", rolled_back)
            error("job failed ${err}")
        }

        // Prevent concurrent builds for the same deployment target
        lock(deployment_desc.deployment_target_bin_id) {
            try {
                defaults = readJSON text: service_desc.defaults
                input_repo = repos.find { repo -> repo.id == defaults.build.input_repo }

                def build_id = utility.get_qairon_build(params.SERVICE, input_repo.type_id, params.RELEASE_BRANCH)
                if (build_id == null || params.FORCE_BUILD) {
                    print("build ${params.SERVICE}")
                    build(job: params.BUILD_JOB_NAME, parameters: [
                        string(name: 'SERVICE', value: params.SERVICE),
                        string(name: 'RELEASE_BRANCH', value: params.RELEASE_BRANCH)
                    ])
                    build_id = utility.get_qairon_build(params.SERVICE, input_repo.type_id, params.RELEASE_BRANCH)
                } else {
                    print("skip ${params.SERVICE} build")
                }

                print("bake ${params.SERVICE} with build ${build_id} for ${params.DEPLOYMENT}")
                build(job: params.BAKE_JOB_NAME, parameters: [
                    string(name: 'SERVICES', value: params.SERVICE),
                    string(name: 'BUILDS', value: build_id),
                    string(name: 'DEPLOYMENT', value: params.DEPLOYMENT)
                ])
                release_id = utility.get_qairon_release(build_id, params.DEPLOYMENT)

                print ("deploy: ${params.SERVICE} release ${release_id} to ${params.DEPLOYMENT}")
                build(job: params.DEPLOY_JOB_NAME, parameters: [
                    string(name: 'SERVICES', value: params.SERVICE),
                    string(name: 'RELEASE', value: release_id),
                    string(name: 'DEPLOYMENT', value: params.DEPLOYMENT)
                ])
                deployed = true

                print ("test: ${params.SERVICE} release ${release_id} deployment ${params.DEPLOYMENT}")
                build(job: params.TEST_JOB_NAME, parameters: [
                    string(name: 'SERVICES', value: params.SERVICE),
                    string(name: 'RELEASE', value: release_id),
                    string(name: 'DEPLOYMENT', value: params.DEPLOYMENT)
                ])

                if (params.STACK_TEST_JOB_NAME) {
                    print ("integration test: ${params.SERVICE} release ${release_id} deployment ${params.DEPLOYMENT}")
                    build(job: params.STACK_TEST_JOB_NAME, parameters: [
                        string(name: 'STACK', value: service_desc.stack_id),
                        string(name: 'STACK_CONFIG', value: params.STACK_TEST_CONFIG),
                        string(name: 'DEPLOYMENT_TARGET_BIN', value: deployment_desc.deployment_target_bin_id),
                        string(name: 'UNIVERSAL_TEST_JOB', value: params.TEST_JOB_NAME)
                    ])
                }
            } catch(e) {
                job_failed = true
                if (deployed) {
                    build(job: params.ROLLBACK_JOB_NAME, parameters: [
                        string(name: 'RELEASE_ID', value: release_id)
                    ])
                    rolled_back = true
                }
            }
            if (!job_failed && params.STACK_PROMOTION_CONFIG) {
                try {
                    // promote the service by invoking one-service-orchestrator for additional environments
                    def promotion_deployments = get_deployments_for_service(params.SERVICE, params.STACK_PROMOTION_CONFIG, deployment_desc.deployment_target_bin_id)
                    promotion_deployments.each { deployment ->
                        print ("promotion: deploy ${params.SERVICE} release ${release_id} to ${deployment}")
                        build(job: env.JOB_NAME, propagate: false, wait: false, parameters: [
                            string(name: 'SERVICE', value: params.SERVICE),
                            string(name: 'RELEASE_BRANCH', value: params.RELEASE_BRANCH),
                            string(name: 'BUILD_ARGS', value: params.BUILD_ARGS),
                            string(name: 'DEPLOYMENT', value: deployment),
                            string(name: 'STACK_TEST_CONFIG', value: params.STACK_TEST_CONFIG),
                            string(name: 'SLACK_CHANNEL', value: params.SLACK_CHANNEL)
                        ])
                    }
                } catch(e) {
                    print("promotion failed")
                    job_failed = true
                }
            }
        } // end lock

        if (job_failed) {
            send_to_slack("FAILURE :twitching:", rolled_back)
            error("job failed")
        } else {
            send_to_slack("SUCCESS :pusheen_dancing:")
        }
    }
}