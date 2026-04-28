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
                            name                : 'DEPLOYMENTS',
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

get_rows(QAIRON_ENDPOINT + "/api/qcli/v1/service/" + SERVICES + "/deployments?page[size]=50")
return resultArray
/$
                                    ]
                            ]
                    ],
                    [
                            $class              : 'CascadeChoiceParameter',
                            referencedParameters: 'DEPLOYMENTS',
                            choiceType          : 'PT_SINGLE_SELECT',
                            description         : 'Select the Builds from the Dropdown List',
                            filterLength        : 3,
                            filterable          : true,
                            name                : 'RELEASE',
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
            releases = response.data
            logger.info("iter: " + iter);
            logger.info(releases.toString());
            println(releases)
            releases.each { release -> resultArray.add(release.id) }
            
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

get_rows(QAIRON_ENDPOINT + "/api/qcli/v1/deployment/" + DEPLOYMENTS + "/releases?page[size]=50&sort=-created_at")
return resultArray
/$
                                    ]
                            ]
                    ]

            ])
    ])

    def release_id = params.RELEASE

    def deployers = [:]
    def deployment_desc
    def service_desc
    def repos
    def deployment_target_desc
    def release_desc
    def repo_map = [:]
    def defaults
    def service_id
    def deploy_obj
    def source_repo
    def source_repo_module
    def deployer
    currentBuild.description = "${params.SERVICES}"

    node('default') {
        cleanWs()
        skipDefaultCheckout()

        container(name: 'qcli') {
            stage(name: 'load data') {
                checkout scm

                release_desc = readJSON text: (sh(script: "qcli release get ${release_id}", returnStdout: true).trim())
                deployment_desc = readJSON text: (sh(script: "qcli deployment get ${release_desc.deployment_id}", returnStdout: true).trim())
                println("DEP_DESC: " + deployment_desc)
                service_id = deployment_desc.service_id
                service_desc = readJSON text: (sh(script: "qcli service get ${service_id}", returnStdout: true).trim())
                repos = readJSON text: (sh(script: "qcli service get_field ${service_id} repos", returnStdout: true).trim())
                deployment_target_bin_desc = readJSON text: (sh(script: "qcli deployment_target_bin get ${deployment_desc.deployment_target_bin_id}", returnStdout: true).trim())
                deployment_target_desc = readJSON text: (sh(script: "qcli deployment_target get ${deployment_target_bin_desc.deployment_target_id} deployment_target", returnStdout: true).trim())

                defaults = readJSON text: service_desc.defaults
                repos.each {
                    println("REPO_MAP ENTRY: " + it.id + "  " + it)
                    repo_map[it.id] = it
                }



                deploy_obj = defaults.deploy
                println("DEFAULTS: " + defaults)
                println("DEPLOY_OBJ: " + deploy_obj)
                println("INPUT_REPO: " + deploy_obj.input_repo)
                source_repo = repo_map[deploy_obj.input_repo]
                println("SOURCE_REPO: " + source_repo)
                source_repo_module = load(env.WORKSPACE + "/nextgen/jenkins/src/com/qairon/jenkins/repos/" + source_repo.type_id + ".Jenkinsfile")
                deployer = load(env.WORKSPACE + "/nextgen/jenkins/src/com/qairon/jenkins/engines/deployer/" + deploy_obj.engine + ".Jenkinsfile")
            }
        }
    }
    stage(name: 'deploy_artifacts') {
        deployer.doit(deployment_desc, service_id, service_desc, release_desc, deployment_target_desc, source_repo, source_repo_module)
    }
}
