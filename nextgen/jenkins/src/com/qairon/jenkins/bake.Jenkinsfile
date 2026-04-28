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
            logger.info(services.toString());
            println(services)
            services.each { service -> resultArray.add(service.id) }
            
            if ('next' in links) {
                iter++
                connection.disconnect()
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
                            description         : 'Select the Builds from the Dropdown List',
                            filterLength        : 3,
                            filterable          : true,
                            name                : 'BUILDS',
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
def MAX_BUILDS=200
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
            builds = response.data
            builds.each { build -> resultArray.add(build.id) }
            
            if ('next' in links && resultArray.size() < MAX_BUILDS) {
                iter++
                connection.disconnect()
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

get_rows(QAIRON_ENDPOINT + "/api/qcli/v1/service/" + SERVICES + "/builds?page[size]=50&sort=-created_at")
return resultArray
/$
                                    ]
                            ]
                    ],
                    [
                            $class              : 'CascadeChoiceParameter',
                            referencedParameters: 'SERVICES',
                            choiceType          : 'PT_SINGLE_SELECT',
                            description         : 'Select the Deployment from the Dropdown List',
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
            logger.info(deployments.toString());
            println(deployments)
            deployments.each { deployment -> resultArray.add(deployment.id) }
            
            if ('next' in links) {
                iter++
                connection.disconnect()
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
                    ]

            ])
    ])

    def dep_id = params.DEPLOYMENT
    println(dep_id)

    def bakers = [:]
    def build_id = params.BUILDS
    def service_id
    def deployment_id = dep_id
    def deployment_desc
    def build_desc
    def service_desc
    def repo_map = [:]
    def source_repo
    def source_repo_module
    def defaults
    def target_repos = []
    def baker_module
    currentBuild.description = params.SERVICES

    node('default') {
        cleanWs()
        skipDefaultCheckout()

        container(name: 'qcli') {
            stage(name: 'load data') {
                checkout scm

                build_desc = readJSON(text: (sh(script: "qcli build get ${build_id}", returnStdout: true).trim()), returnPojo: true)
                service_id = build_desc.service_id
                deployment_desc = readJSON text: (sh(script: "qcli deployment get ${deployment_id}", returnStdout: true).trim())
                service_desc = readJSON(text:sh(script: "qcli service get ${service_id}", returnStdout: true).trim())
                repos = readJSON(text:sh(script: "qcli service get_field $service_id repos", returnStdout: true).trim())
                repos.each {
                    repo_map[it.id] = it
                }
                defaults = readJSON text: service_desc.defaults

                bake_obj = defaults.bake
                source_repo = repo_map[bake_obj.input_repo]
                source_repo_module = load(env.WORKSPACE + "/nextgen/jenkins/src/com/qairon/jenkins/repos/" + source_repo.type_id + ".Jenkinsfile")
                baker_module = load(env.WORKSPACE + "/nextgen/jenkins/src/com/qairon/jenkins/engines/baker/" + bake_obj.engine + ".Jenkinsfile")

                bake_obj.output_repos.each {
                    def target_repo_module = load(env.WORKSPACE + "/nextgen/jenkins/src/com/qairon/jenkins/repos/" + repo_map[it].type_id + ".Jenkinsfile")
                    target_repos.add(['module': target_repo_module, 'repo': repo_map[it]])
                }
            }
        }

        stage(name: 'bake_artifacts') {
            baker_module.doit(service_id, build_desc, deployment_desc, source_repo, source_repo_module, target_repos)
        }
    }
}
