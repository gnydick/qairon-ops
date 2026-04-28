package com.qairon.jenkins.engines.baker

library("utility_lib@${scm.branches[0].name}")
import com.qairon.jenkins.configs.BakeConfig
import com.qairon.jenkins.configs.Config


def doit(service_id, build_desc, deployment_desc, source_repo, source_repo_module, target_repos) {
    def bake_number = env.BUILD_NUMBER

    node('helm-installer'){
        checkout scm

        def cfg = this.load_config(build_desc, deployment_desc, bake_number)

        this.checkout_into_work_dir(source_repo_module, source_repo, cfg)
        this.bake(cfg)
        target_repos.each{ repo ->
            this.publish(cfg, repo)
        }
        this.update_qairon(build_desc, deployment_desc, bake_number)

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
    cfg.dir.work = cfg.dir.temp+"/output/"

    return cfg
}

def checkout_into_work_dir(source_repo_module, source_repo, cfg) {
    container(name: 'aws-cli') {
        stage("checkout") {
            dir (cfg.dir.temp) {
                // def source_repo_defaults = readJSON text: source_repo.defaults
                // def credentials = utility.get_secret_string(source_repo_defaults.secret_id)
                def vcs_vars = source_repo_module.pull(source_repo, cfg.build_desc.vcs_ref)
                return vcs_vars
            }
        }
    }
}


def bake(BakeConfig cfg) {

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

    // -- bake with ops configs
    container(name: 'qcli') {
        stage(name: 'bake') {
            dir(cfg.dir.temp) {
                def command = $/
                    qcli bake files "${cfg.deployment_desc.id}" "${cfg.build_desc.id}" ${cfg.tag} 
                /$
                sh script: command, returnStdout: true
            }
        }
    }

    // -- run make command for the service
    def service_name = cfg.service_desc.name
    container(name: 'qcli') {
        stage(name: 'run make') {
            dir(cfg.dir.temp) {
                cmd = $/
                        make -f ./build/Makefile bake project=${service_name}
                    /$
                sh script: cmd
            }
        }
    }
}


def publish(Config cfg, target) {
    container(name: 'aws-cli') {
        stage(name: 'publish') {
                def src_location = cfg.dir.work
                def dst_location = cfg.target.uri
                target.module.push(target.repo, src_location, dst_location)
        }
    }
}

def update_qairon(build_desc, deployment_desc, bake_job_number){
    container(name: 'qcli') {
        stage(name: 'register release') {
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
