package com.qairon.jenkins.utility.src.com.qairon.jenkins.artifacts

class BakeArtifact extends Artifact {

    BakeArtifact(service_desc, deployment_desc, bake_tag) {
        def location = deployment_desc.id.replaceAll(':', '/')

        this.name = ("${service_desc.name}-${deployment_desc.tag}-${bake_tag}").replaceAll('[^a-zA-Z0-9-]', '-')
        this.uri = "release/${location}/${bake_tag}/"
    }
}
