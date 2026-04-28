package com.qairon.jenkins

library("utility_lib@${scm.branches[0].name}")

timestamps {
    properties([
            parameters([
                    [
                            $class      : 'ChoiceParameter',
                            choiceType  : 'PT_SINGLE_SELECT',
                            description : 'Select the Service from the Dropdown List',
                            filterLength: 3,
                            filterable  : true,
                            name        : 'SERVICES',
                            script      : [
                                    $class: 'GroovyScript',
                                    script: [
                                            classpath: [],
                                            sandbox  : false,
                                            script   :
                                                    $/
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
                    ],
                    [
                            $class              : 'CascadeChoiceParameter',
                            referencedParameters: 'SERVICES',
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
                                            script   :
                                                    $/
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
            deployments = response.data
            logger.info("iter: " + iter);
            logger.info(deployments.toString());            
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

get_rows(QAIRON_ENDPOINT + '/api/qcli/v1/service/' + SERVICES + '/deployments?page[size]=50')
return resultArray
/$
                                    ]
                            ]
                    ]
            ])
    ])



    def deployers = [:]
    def deployment_desc
    def service_desc
    def deployment_target_desc
    def repo_map = [:]
    def defaults
    def service_id
    def deploy_obj
    def source_repo
    def source_repo_module
    def deployer
    def deployment_id = params.DEPLOYMENT
    node('default') {
        skipDefaultCheckout()
        currentBuild.description = params.SERVICES

        container(name: 'qcli') {
            stage(name: 'load data') {
                checkout scm

                deployment_desc = readJSON text: (sh(script: "qcli deployment get ${deployment_id}", returnStdout: true).trim())
                deployment_target_bin_desc = readJSON text: (sh(script: "qcli deployment_target_bin get ${deployment_desc.deployment_target_bin_id}", returnStdout: true).trim())
                deployment_target_desc = readJSON text: (sh(script: "qcli deployment_target get ${deployment_target_bin_desc.deployment_target_id}", returnStdout: true).trim())
                service_desc = readJSON text: (sh(script: "qcli service get ${deployment_desc.service_id}", returnStdout: true).trim())
                service_id = service_desc.id
                defaults = readJSON text: service_desc.defaults
                repos = readJSON text: (sh(script: "qcli service get_field ${service_id} repos", returnStdout: true).trim())

                repos.each {
                    repo_map[it.id] = it
                }

                deploy_obj = defaults.deploy
                source_repo = repo_map[deploy_obj.input_repo]
                source_repo_module = load(env.WORKSPACE + "/nextgen/jenkins/src/com/qairon/jenkins/repos/" + source_repo.type_id + ".Jenkinsfile")
                tester = load(env.WORKSPACE + "/nextgen/jenkins/src/com/qairon/jenkins/engines/tester/" + deploy_obj.engine + ".Jenkinsfile")
            }
        }
    }
    stage(name: 'run_test') {
        tester.doit(service_id, service_desc, deployment_desc, deployment_target_desc, source_repo, source_repo_module)
    }
}
