package com.qairon.jenkins.engines.baker

library("utility_lib@${scm.branches[0].name}")
import com.qairon.jenkins.configs.BakeConfig
import com.qairon.jenkins.configs.Config

import groovy.json.JsonSlurperClassic
import groovy.json.JsonOutput


def doit(service_id, build_desc, deployment_desc, source_repo, source_repo_module, target_repos) {
    def bake_number = env.BUILD_NUMBER

    node('helm-installer'){
        checkout scm

        def cfg = this.load_config(build_desc, deployment_desc, bake_number)

        this.download_dags(cfg, source_repo_module, source_repo)
        this.bake_dags(cfg)
        target_repos.each{ repo ->
            this.publish_dags(cfg, repo)
        }
        this.register_dags(build_desc, deployment_desc, bake_number)

        this.cleanup(cfg)
    }
}

def load_config(build_desc, deployment_desc, tag) {
    def service_desc
    container(name: 'qcli') {
        stage('load config') {
            service_desc = readJSON text: (sh(script: "qcli service get ${build_desc.service_id}", returnStdout: true).trim())
        }
    }
    // construct bake config
    BakeConfig cfg = new BakeConfig(service_desc, build_desc, deployment_desc, tag)
    cfg.dir.work = cfg.dir.temp+"/dags/"

    return cfg
}


def download_dags(Config cfg, source_repo_module, source_repo) {
    container(name: 'helm') {
        stage(name: 'download dags') {
                def src_location = cfg.source.uri
                def dst_location = cfg.dir.work
                source_repo_module.pull(source_repo, src_location, dst_location)
        }
    }
}

def get_tag_from_id(build_id) {
    return build_id.split(':').last()
}

def get_external_variables_for_bake(service_name) {
    def job_parameters = '{"ECR_BUILD_ID":"imvu:dataeng:data-jobs-worker:14"}'
    if (params['JOB_PARAMETERS']) {
        job_parameters = params.JOB_PARAMETERS
    }
    def jsonSlurper = new JsonSlurperClassic()
    def json = jsonSlurper.parseText (job_parameters)
    json['ECR_TAG'] = this.get_tag_from_id(json['ECR_BUILD_ID'])
    json['SERVICE_NAME'] = service_name
    def str = JsonOutput.toJson(json).replace("\"", "\'")
    println("extrenal config: $str")
    return str
}

def bake_dags(BakeConfig cfg) {

    // -- extra config
//    def service_name      = utility.get_safe_python_identifier(cfg.service_desc.name)
    def service_name      = cfg.service_desc.name
    def external_variable = get_external_variables_for_bake(service_name)

    // -- apply config from qairon ops
    def deployment_path = utility.get_path_for_qairon_id(cfg.deployment_desc.id)
    container(name: 'helm') {
        stage(name: 'copy configs') {
                def extraction_dir = cfg.dir.temp
                def command = $/
                    set -x
                    rsync -var nextgen/ops/deployments$/${deployment_path}/ ${extraction_dir}                                                                                
                    /$
                sh script: command

        }
    }

    // -- bake with service_config
    container(name: 'qcli') {
        stage(name: 'bake dags') {
            dir(cfg.dir.work) {
                def command = $/
                    export JOB_PARAMETERS="${external_variable}"
                    qcli bake files "${cfg.deployment_desc.id}" "${cfg.build_desc.id}" ${cfg.tag} 
                /$
                sh script: command, returnStdout: true
            }
        }
    }
}


def publish_dags(Config cfg, target) {
    container(name: 'aws-cli') {
        stage(name: 'publish') {
                def src_location = cfg.dir.work
                def dst_location = cfg.target.uri
                target.module.push(target.repo, src_location, dst_location)
        }
    }
}

def register_dags(build_desc, deployment_desc, bake_job_number){
    container(name: 'qcli') {
        stage(name: 'register dags') {
                sh script: $/
                    qcli release create ${build_desc.id} ${deployment_desc.id} $bake_job_number                    
                /$
        }
    }
}


def cleanup(Config cfg) {
    container(name: 'qcli') {
        stage(name: 'cleanup') {
            dir(cfg.dir.temp) {
                deleteDir()
            }
        }
    }
}


return this
