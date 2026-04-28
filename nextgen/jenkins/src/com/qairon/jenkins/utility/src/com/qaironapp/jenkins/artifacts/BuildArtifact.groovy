package com.qairon.jenkins.utility.src.com.qairon.jenkins.artifacts

class BuildArtifact extends Artifact {

    BuildArtifact(service_desc, build_tag) {
        def location = service_desc.id.replaceAll(':', '/')

        this.name = ("${service_desc.name}-${build_tag}").replaceAll('[^a-zA-Z0-9-]', '-')
        this.uri = "build/${location}/${build_tag}/"
    }

}