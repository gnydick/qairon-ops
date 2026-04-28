package com.qairon.jenkins.utility.src.com.qairon.jenkins.configs

import com.qairon.jenkins.artifacts.BakeArtifact
import com.qairon.jenkins.artifacts.BuildArtifact
import com.qairon.jenkins.path.Dir

class BakeConfig extends Config {
    def build_desc;
    def deployment_desc;

    BakeConfig (service_desc, build_desc, deployment_desc, tag) {
        this.service_desc     = service_desc;
        this.service_defaults = toJSON(service_desc.defaults)
        this.tag              = tag

        this.build_desc       = build_desc;
        this.deployment_desc  = deployment_desc;

        this.source  = new BuildArtifact(service_desc, build_desc.build_num)
        this.target  = new BakeArtifact(service_desc, deployment_desc, tag)

        this.dir = new Dir(service_desc)
    }
}