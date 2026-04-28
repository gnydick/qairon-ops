package com.qairon.jenkins.utility.src.com.qairon.jenkins.configs

import com.qairon.jenkins.artifacts.Artifact
import com.qairon.jenkins.path.Dir
import groovy.json.JsonSlurperClassic

abstract class Config {
    def service_desc;
    def service_defaults
    String tag

    Artifact source;
    Artifact target;

    Dir dir;

    @NonCPS
    def toJSON(str) {
        def jsonSlurper = new JsonSlurperClassic()
        def json = jsonSlurper.parseText ('{}')
        if (str != "" && str != null) {
            json = jsonSlurper.parseText(str)
        }
        return json
    }

}

