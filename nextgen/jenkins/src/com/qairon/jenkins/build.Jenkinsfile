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
                            name        : 'SERVICE',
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
//                TODO change this to get the repo url from the "repo" object
                    string(name: 'RELEASE_BRANCH', defaultValue: '', description: 'use "tags/vX.Y.Z" for releases. branches that are not tags do not get published to the automation framework', trim: true),
                    string(name: 'BUILD_ARGS', defaultValue: '', description: 'Optional field for using specific build option without commiting it to source code. Ex. like debug, test, exprmt, optimized; this option will be described inside source repo', trim: true),


            ])
    ])

    datadog(tags: ["qairon_service:${params.SERVICE.replaceAll(':', '-')}"]) {
        def svc_id = params.SERVICE
        println(svc_id)
        node('default') {
            skipDefaultCheckout()
            currentBuild.description = "${svc_id} ${params.RELEASE_BRANCH}"
            def builders = [:]
            def defaults
            def service_desc
            def repo_map = [:]
            def builder_obj
            def builder_module
            def source_repo
            def source_repo_module
            def target_repos = []
            def build_args = params.BUILD_ARGS

            container(name: 'qcli') {
                stage(name: 'load data') {
                    checkout scm
                    def get_svc_cmd = "qcli service get $svc_id"
                    service_desc = readJSON text: (sh(script: get_svc_cmd, returnStdout: true).trim())
                    defaults = readJSON text: service_desc.defaults

                    def get_repos_cmd = "qcli service get_field $svc_id repos"
                    def repos = readJSON text: (sh(script: get_repos_cmd, returnStdout: true).trim())
                    repos.each {
                        if (defaults.containsKey('build_output_params')) {
                            if (defaults.build_output_params.containsKey(it.id)) {
                                it['params'] = defaults.build_output_params[it.id]
                            }
                        }
                        repo_map[it.id] = it
                    }

                    builder_obj = defaults.build
                    builder_module = load(env.WORKSPACE + "/nextgen/jenkins/src/com/qairon/jenkins/engines/builder/" + builder_obj.engine + ".Jenkinsfile")
                    source_repo = repo_map[builder_obj.input_repo]
                    source_repo_module = load(env.WORKSPACE + "/nextgen/jenkins/src/com/qairon/jenkins/repos/" + repo_map[builder_obj.input_repo].type_id + ".Jenkinsfile")

                    builder_obj.output_repos.each {
                        def target_repo_module = load(env.WORKSPACE + "/nextgen/jenkins/src/com/qairon/jenkins/repos/" + repo_map[it].type_id + ".Jenkinsfile")
                        target_repos.add(['module': target_repo_module, 'repo': repo_map[it]])
                    }
                }
            }

            stage(name: 'build blobs') {
                builder_module.doit(service_desc, source_repo, source_repo_module, target_repos, build_args)
            }
        }
    }
}
