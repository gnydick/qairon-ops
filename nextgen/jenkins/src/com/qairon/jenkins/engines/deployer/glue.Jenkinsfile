package com.qairon.jenkins.engines.deployer


library("utility_lib@${scm.branches[0].name}")
import com.qairon.jenkins.configs.DeployConfig
import com.qairon.jenkins.configs.Config


def doit(deployment_desc, service_id, service_desc, release_desc, deployment_target_desc, source_repo, source_repo_module) {
    node('helm-installer') {
        def cfg = new DeployConfig(service_desc, release_desc, deployment_desc, deployment_target_desc)

        this.download_dags(cfg, source_repo_module, source_repo)
        this.deploy_dags(cfg)
    }
}


def download_dags(Config cfg, source_repo_module, source_repo) {
    container(name: 'aws-cli') {
        stage(name: 'download release') {
                def src_location = cfg.source.uri
                def dst_location = cfg.dir.work
                source_repo_module.pull(source_repo, src_location, dst_location)
        }
    }
}

def deploy_dags(DeployConfig cfg) {
    def spoke_profile = cfg.target_defaults.spoke_profile
    def target_bucket = cfg.target_defaults.s3url
    def service_name  = cfg.service_desc.name

    assert target_bucket != null

    container(name: 'helm') {
        stage(name: 'deploy into glue') {
                def src_location = cfg.dir.work
                def dst_location = "${target_bucket}/${service_name}"
                def command = $/
                    export AWS_PROFILE=${spoke_profile}
                    aws s3 sync --delete ${src_location} ${dst_location}
                /$
                sh script: command
            }
    }
}



return this
