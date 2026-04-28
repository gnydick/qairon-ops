package com.qairon.jenkins

library("utility_lib@${scm.branches[0].name}")

def get_deployment_map(deployment_target_bin_id, services) {
    def services_map = [:]
    def deployments = utility.get_deployments_for_bin(deployment_target_bin_id)
    deployments.each { deployment ->
        if (services.contains(deployment.service_id)) {
            services_map[deployment.service_id] = deployment.id
        }
    }
    return services_map
}

def fetch_stack = $/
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
            stacks = response.data
            logger.info("iter: " + iter);
            logger.info(stacks.toString());
            println(stacks)
            stacks.each { stack -> resultArray.add(stack.id) }
            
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

get_rows(QAIRON_ENDPOINT + "/api/qcli/v1/stack?page[size]=50")
return resultArray
/$


timestamps {
    properties([
            parameters([
                    [
                            $class      : 'ChoiceParameter',
                            choiceType  : 'PT_SINGLE_SELECT',
                            description : 'Select the Stack from the Dropdown List',
                            filterLength: 3,
                            filterable  : true,
                            name        : 'STACK',
                            script      : [
                                    $class: 'GroovyScript',
                                    script: [
                                            classpath: [],
                                            sandbox  : false,
                                            script   : fetch_stack
                                    ]
                            ]
                    ],
                    [
                            $class              : 'CascadeChoiceParameter',
                            name                : 'STACK_CONFIG',
                            referencedParameters: 'STACK',
                            choiceType          : 'PT_SINGLE_SELECT',
                            description         : 'Select the Config from the Dropdown List',
                            filterLength        : 3,
                            filterable          : true,
                            script              : [
                                    $class: 'GroovyScript',
                                    script: [
                                            classpath: [],
                                            sandbox  : false,
                                            script   : $/import jenkins.model.Jenkins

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
            stacks = response.data
            logger.info("iter: " + iter);
            logger.info(stacks.toString());
            println(stacks)
            stacks.each { stack -> resultArray.add(stack.id) }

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

get_rows(QAIRON_ENDPOINT + "/api/qcli/v1/stack/" + STACK + "/configs?page[size]=50")
return resultArray
/$
                                    ]
                            ]
                    ],
                    string(name: 'DEPLOYMENT_TARGET_BIN', description: 'Test deployments for this bin'),
                    string(name: 'UNIVERSAL_TEST_JOB', defaultValue: 'CICD/universal-test', description: 'universal test job path')
            ])
    ])

    node('default') {
        def services_map
        skipDefaultCheckout()
        currentBuild.description = params.STACK
        stage('load data') {
            container(name: 'qcli') {
                stage(name: 'load data') {
                    def stack_config = readJSON text: (sh(script: "qcli stack_config get ${params.STACK_CONFIG}", returnStdout: true).trim())
                    def stack_service_list = readJSON text: stack_config.config
                    services_map = get_deployment_map(params.DEPLOYMENT_TARGET_BIN, stack_service_list.services)
                }
            }
        }
        stage(name: 'run_test') {
            services_map.each { service, deployment ->
                build(job: params.UNIVERSAL_TEST_JOB, parameters: [
                    string(name: 'SERVICES', value: service),
                    string(name: 'DEPLOYMENT', value: deployment)
                ])
            }
        }
    }
}
