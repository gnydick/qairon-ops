// This job gets called from Swarm tests
import groovy.json.JsonOutput
library("utility_lib@${scm.branches[0].name}")

def repo, repo_credentials

properties([
    parameters([
        string(name: 'CHANGE', description: 'Shelf changelist number to test'),
        string(name: 'UPDATE', description: 'Update callback URL'),
        string(name: 'STREAM', description: 'For example DL'),
        string(name: 'SERVICE', description: 'qairon service id'),
        string(name: 'TARGET', description: 'target in DAG json'),
        string(name: 'CONFIGURATION', defaultValue: 'default', description: 'configuration section in DAG json'),
        string(name: 'GAME_CI_JOB_NAME', defaultValue: 'CICD/universal-build', description: 'Name of test build job to run')
    ])
])

def repo_info
stage('get repo info') {
    repo_info = utility.get_qairon_repo_info("p4:astral")
}

def p4ticket
node('linux-p4') {
    container('linux-p4') {
        withEnv(['P4_WS=/home/jenkins/p4']) {
            stage('Get P4 ticket') {
                checkout scm
                p4_module = load(env.WORKSPACE + "/nextgen/jenkins/src/com/qairon/jenkins/repos/p4.Jenkinsfile")
                connect_info = p4_module.pull(repo_info.repo, "DL", repo_info.credentials)
                p4ticket = connect_info.env.P4TICKET
            }
        }
    }
}

node('default') {
    def vcs_id
    def update_callback
    stage('Startup') {
        vcs_id = params.STREAM
        if (params.CHANGE) {
            vcs_id += "+${params.CHANGE}"
        }
        println "vcs id is ${vcs_id}"
        currentBuild.description = vcs_id

        // Add -ext to Swarm callback URL
        update_callback = params.UPDATE.replaceAll('^https://perforce\\.corp\\.imvu\\.com/', 'https://perforce-ext.corp.imvu.com/')
        println "update callback is ${update_callback}"

        send_status_to_swarm(update_callback, p4ticket, "running")
    }

    def status = 'pass'
    stage('Run the test build job') {
        try {
            def orchestration_args = [ configuration: params.CONFIGURATION, target: params.TARGET ]
            build(job: params.GAME_CI_JOB_NAME, parameters: [
                string(name: 'SERVICE', value: params.SERVICE),
                string(name: 'RELEASE_BRANCH', value: vcs_id),
                string(name: 'BUILD_ARGS', value: JsonOutput.toJson(orchestration_args))
            ])
        } catch (e) {
            status = "fail"
            this.currentBuild.result = "FAILURE"
        }
    }
    send_status_to_swarm(update_callback, p4ticket, status)
}

def send_status_to_swarm(update_callback, p4ticket, status) {
    stage("Send ${status} job status to Swarm") {
        command = $/
            set -x
            curl -X POST ${update_callback} -i -u "perforce_automation:${p4ticket}" -d '{"url": "${env.BUILD_URL}", "status": "${status}"}' -H "Content-Type: application/json"
        /$
        sh command
    }
}
