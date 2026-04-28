/*
"shell" deployment engine
runs a shell script in a repo and passes it a single parameter, RELEASE_ID
sample service DSL:

   {
       "build": { "engine": "make",
                  "engine_parameters": { "jenkins_node": "incrbld-1"}, "input_repo": "p4:astral", "output_repos": [ "s3:astral" ] },
       "bake": { "engine": "copy", "input_repo": "s3:astral", "output_repos": [ "s3:astral" ] },
       "deploy": { "engine": "shell", "input_repo":"p4:astral",
                  "engine_parameters": {"jenkins_node": "p4client", "script": "astral-client/astral/qairon-cicd/bbd_scripts/content_ingest.sh" } }
   }

DSL notes:
     engine_parameters.script
         path to the script to run, from root of the repo
         e.g. deploy.engine_parameters.script = "astral-client/astral/qairon-cicd/bbd_scripts/content_ingest.sh"
     engine_parameters.jenkins_node
         jenkins node to run the script on
     deployment_config
         optional, can be used to pass a secret to the script, see notes on get_secret below

script logic:
- checks out the specified repo on the specified node
-- uses vcs_ref associated with the build for the release that's being deployed (vcs_ref = release.build.vcs_ref)
- set ENV VARs for secrets in deployment config
- run sh ${engine_parameters.script} ${release-id}

*/
package com.qairon.jenkins.engines.deployer

def doit(deployment_desc, service_id, service_desc, release_desc, deployment_target_desc, source_repo, source_repo_module) {
    def build_desc, secret_vars
    node('default') {
        container('qcli') {
            build_desc = readJSON text: (sh(script: "qcli build get ${release_desc.build_id}", returnStdout: true).trim())
            print("===BUILD_DESC===")
            print(build_desc)
            secret_vars = this.get_secrets(deployment_desc)
        }
    }
    def vcs_ref = build_desc.vcs_ref
    def service_defaults = readJSON text: service_desc.defaults

    node(service_defaults.deploy.engine_parameters.jenkins_node) {
        def source_repo_defaults = readJSON text: source_repo.defaults
        def credentials = utility.get_secret_string(source_repo_defaults.secret_id)
        def vcs_vars = source_repo_module.pull(source_repo, vcs_ref, credentials)
        dir(vcs_vars.root_dir) {
            def vars = vcs_vars.env + secret_vars
            withEnv(vars.collect { var -> "${var.key}=${var.value}" }) {
                cmd = $/
                    chmod +x ${service_defaults.deploy.engine_parameters.script}
                    ${service_defaults.deploy.engine_parameters.script} ${release_desc.id}
                /$
                sh script:cmd
            }
        }
    }
}

// returns a map:
// - keys are the names of the config, converted to upper case
// - values are the secret strings from qairon
// the secrets are then exported to the script as env vars
// e.g [ "AUTH_SERVER_CREDS": "{'username':'qairon','password':'*REDACTED*'}" ]
def get_secrets(deployment_desc) {
    def secrets = [:]
    print("get secrets")
    def configs = readJSON text: (sh(script: "qcli deployment get_field ${deployment_desc.id} configs", returnStdout: true).trim())
    print(configs)
    configs.each {
        if (it.template_id == "secret_name_map_item") {
            def config = readJSON text:it.config
            podTemplate(inheritFrom:'default', serviceAccount:config.service_account) {
                node(POD_LABEL) {
                    container('qcli') {
                        secret = sh(script: "qcli aws get_secret_string ${deployment_desc.id} ${it.name}", returnStdout: true).trim()
                    }
                }
            }
            secrets[it.name.toUpperCase()] = secret
        }
    }
    print("secret names:")
    secrets.each {
        key, value -> print key
    }
    return secrets
}

return this