package com.qairon.jenkins.utility.src.com.qairon.jenkins.configs

import com.qairon.jenkins.artifacts.BuildArtifact
import com.qairon.jenkins.artifacts.NoArtifact
import com.qairon.jenkins.path.Dir


class BuildConfig extends Config{

    BuildConfig (service_desc, tag) {
        this.service_desc     = service_desc;
        this.service_defaults = toJSON(service_desc.defaults)
        this.tag              = tag

        this.source  = new NoArtifact()
        this.target  = new BuildArtifact(service_desc, tag)

        this.dir = new Dir(service_desc)
    }

}