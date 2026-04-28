package com.qairon.jenkins.lib.vars

import groovy.json.JsonOutput


// get the build for a specific vcs_id
def get_build(service_id, type_id, vcs_id) {
    def QAIRON_FILTER = [
            ['and': [
                    ['name': 'service_id', 'op': 'eq', 'val': service_id],
                    ['name': 'vcs_ref', 'op': 'eq', 'val': vcs_id]
            ]
            ]]
    def filter_str = JsonOutput.toJson(QAIRON_FILTER)
    def cmd = "curl -sS -G -H 'Accept: application/vnd.api+json' ${env.QAIRON_ENDPOINT}/api/qcli/v1/build --data-urlencode 'filter[objects]=${filter_str}'"
    def builds_resp = readJSON text: (sh(script: cmd, returnStdout: true).trim())
    def builds = builds_resp.data
    if (builds.size() > 0) {
        latest_build = builds.max { it.build_num }
        print("found build ${latest_build.id} for service ${service_id}")
        print(latest_build)
        return latest_build.id
    }
    // Callers expect null result when no match
}

def get_release(build_id, deployment_id) {
    def QAIRON_FILTER = [
            ['and': [
                    ['name': 'build_id', 'op': 'eq', 'val': build_id],
                    ['name': 'deployment_id', 'op': 'eq', 'val': deployment_id]
            ]
            ]]
    def filter_str = JsonOutput.toJson(QAIRON_FILTER)
    def cmd = "curl --retry 5 -sS -G -H 'Accept: application/vnd.api+json' ${env.QAIRON_ENDPOINT}/api/qcli/v1/release --data-urlencode 'q=${filter_str}'"
    def releases_resp = readJSON text: (sh(script: cmd, returnStdout: true).trim())
    def releases = releases_resp.data
    if (releases && releases.size() > 0) {
        latest_release = releases.max { it.build_num }
        print("found release ${latest_release.id} for ${build_id} on ${deployment_id}")
        print(latest_release)
        return latest_release.id
    }
    // Callers expect null result when no match
}


def get_path(id) {
    return id.replaceAll(':', '/')
}
