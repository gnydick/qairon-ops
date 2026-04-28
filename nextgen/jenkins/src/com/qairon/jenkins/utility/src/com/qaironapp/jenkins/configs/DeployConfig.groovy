package com.qairon.jenkins.utility.src.com.qairon.jenkins.configs

import com.qairon.jenkins.artifacts.BakeArtifact
import com.qairon.jenkins.artifacts.NoArtifact
import com.qairon.jenkins.path.Dir

class DeployConfig extends Config{
    def service_desc;
    def deployment_desc;
    def release_desc;
    def deployment_target_desc;
    def target_defaults

    DeployConfig(service_desc, release_desc, deployment_desc, deployment_target_desc) {
        this.service_desc               = service_desc;
        this.deployment_desc            = deployment_desc;
        this.release_desc               = release_desc;
        this.deployment_target_desc     = deployment_target_desc;
        this.target_defaults            = toJSON(deployment_target_desc.defaults)

        this.source  = new BakeArtifact(service_desc, deployment_desc, release_desc.build_num)
        this.target  = new NoArtifact()

        this.dir = new Dir(service_desc)
    }
}
