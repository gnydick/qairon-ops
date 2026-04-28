package com.qairon.jenkins.utility.vars

import groovy.json.JsonOutput

// TODO: this needs to be converted to actual file&path aware code using methods like
// equivalents to bash's basename and dirname. Parsing ourselves is more work than we
// need to do or maintain
def create_filename_with_bn(path_to_file, build_num) {
// This func returns updated filename for upload/download with inserted Build Number in it;
// ex: path_to_file -> result:
//     ./output/custom_engine.zip -> custom_engine-55.zip
//     /home/user/jenkins/build_blob -> build_blob-55
//     upload_file.jpeg -> upload_file-55.jpeg
    def file = path_to_file.tokenize('/')[-1]
    def file_splitted = file.tokenize('.')
    def updated_filename
    if (file_splitted.size > 1) {
        updated_filename = "${file_splitted[0]}-${build_num}." + file_splitted[1..-1].join('.')
    } else {
        updated_filename = "${file_splitted[0]}-${build_num}"
    }
    return updated_filename
}

// needs to be called in an environment with curl and aws
def get_secret_string(secret_nickname, data_format = 'json' ) {
    def aws_secret_id = null
    // TODO: Refactor it to use qcli after qcli will be installed to builders;
    def jenkins_deployment_id = env['JENKINS_NODE_DEPLOYMENT_ID']
    if (!jenkins_deployment_id) {
        jenkins_deployment_id = env['JENKINS_DEPLOYMENT_ID']
    }
    def configs_resp = readJSON text: (sh(script: "curl -gsS -H 'Accept: application/vnd.api+json' ${env.QAIRON_ENDPOINT}/api/qcli/v1/deployment/${jenkins_deployment_id}/configs?page[size]=100", returnStdout: true).trim())
    def configs = configs_resp.data
    for (config in configs) {
        if (config.template_id == "secret_name_map_item" && config.name == secret_nickname) {
            def config_value = readJSON(text: config.config)
            aws_secret_id = config_value[secret_nickname]
            print("${secret_nickname} is aws secret arn: ${aws_secret_id}")
            break;
        }
    }
    if (!aws_secret_id){
        throw new Exception("Couldn't collect AWS secret id nicknamed ${secret_nickname} for ${jenkins_deployment_id} deployment")
    }
    def aws_secret_wrapper = readJSON(text: sh(script: "aws secretsmanager get-secret-value --secret-id ${aws_secret_id} --version-stage AWSCURRENT", returnStdout:true).trim())
    def secret_string
    if (data_format == 'json') {
        secret_string = readJSON text: aws_secret_wrapper.SecretString
    } else {
        secret_string = aws_secret_wrapper.SecretString
    }
    return secret_string
}

def get_fleet_name_from_release_id(release_id) {
    def release_response = readJSON text: (sh(script: "curl -sS -H 'Accept: application/vnd.api+json' ${env.QAIRON_ENDPOINT}" + "/api/qcli/v1/release/${release_id}?include=build", returnStdout: true).trim())
    def release_desc = release_response.data
    def build_desc = release_response.included[0]
    def service_id = build_desc.service_id
    def build_build_num = build_desc.build_num
    def release_build_num = release_desc.build_num
    def build_ver = build_desc.ver
    return "${service_id}:${build_build_num}:${release_build_num}:${build_ver}"
}

// DL, DL@123, DL+abc, DL@123+abc are all valid
def parse_p4_vcs_id(p4_vcs_id) {
    def p4_changelist_id, p4_stream, p4_shelf_id
    if (p4_vcs_id.contains('@')) {
        (p4_stream, p4_changelist_id) = p4_vcs_id.tokenize('@')
        if (p4_changelist_id.contains('+')) {
            (p4_changelist_id, p4_shelf_id) = p4_changelist_id.tokenize('+')
        }
    } else if (p4_vcs_id.contains('+')) {
        (p4_stream, p4_shelf_id) = p4_vcs_id.tokenize('+')
    } else {
        p4_stream = p4_vcs_id
    }
    return [p4_stream, p4_changelist_id, p4_shelf_id]
}

def get_input_repo_for_service(service_id) {
    service = readJSON text: (sh(script: "qcli service get ${service_id}", returnStdout: true).trim())
    service_defaults = readJSON text: service.defaults
    repo = readJSON text: (sh(script: "qcli repo get ${service_defaults.build.input_repo}", returnStdout: true).trim())
    return repo
}

def get_qairon_repo_info(repo_id) {
    def repo, repo_credentials
    node('default') {
        container(name: 'qcli') {
            repo = readJSON text: (sh(script: "qcli repo get ${repo_id}", returnStdout: true).trim())
            repo_defaults = readJSON text: repo.defaults
            if (repo_defaults.secret_id) {
                repo_credentials = readJSON text: (sh(script: "qcli aws get_secret_string ${JENKINS_DEPLOYMENT_ID} ${repo_defaults.secret_id}", returnStdout: true).trim())
            }
        }
    }
    return [repo: repo, credentials: repo_credentials]
}

def get_p4_connect_info(repo, credentials, stream) {
    def p4_module = load(env.WORKSPACE + "/nextgen/jenkins/src/com/qairon/jenkins/repos/p4.Jenkinsfile")
    def connect_info = p4_module.pull(repo, stream, credentials)
    return connect_info
}

// get the build id for a specific vcs_id
def get_qairon_build(service_id, repo_type_id, vcs_id) {
    def build_id
    def build = get_qairon_build_record(service_id, repo_type_id, vcs_id)
    if (build) {
        build_id = build.id
    }
    return build_id
}

// get the build for a specific vcs_id
def get_qairon_build_record(service_id, repo_type_id, vcs_id) {
    print("get_qairon_build_record(${service_id}, ${repo_type_id}, ${vcs_id})")
    def vcs_match
    if (repo_type_id == "p4") {
        def (stream, id, shelf) = parse_p4_vcs_id(vcs_id)
        vcs_match = shelf ? "${stream}@${id}+${shelf}" : "${stream}@${id}"
    } else {
        vcs_match = vcs_id
    }
    def QAIRON_FILTER = [["name":"service_id","op":"eq","val":service_id],["name":"vcs_ref","op":"eq","val":vcs_match]]
    def filter_str = JsonOutput.toJson(QAIRON_FILTER)
    def builds = query_qairon("/api/qcli/v1/build", filter_str)
    if (builds.size() > 0) {
        latest_build = builds.max { it.build_num }
        print("found build ${latest_build.id} for VCS ID ${vcs_match}")
        return latest_build
    }
    // Callers expect null result when no match
}

def get_qairon_release(build_id, deployment_id) {
    def release_id
    def release = get_qairon_release_record(build_id, deployment_id)
    if (release) {
        release_id = release.id
    }
    return release_id
}

def get_qairon_release_record(build_id, deployment_id) {
    print("get_qairon_release_record(${build_id}, ${deployment_id}")
    def QAIRON_FILTER = [
            ['and': [
                    ['name': 'build', 'op': 'has', 'val': ['name': 'id', 'op': 'eq', 'val': build_id]],
                    ['name': 'deployment', 'op': 'has', 'val': ['name': 'id', 'op': 'eq', 'val': deployment_id]]]
            ]]
    def filter_str = JsonOutput.toJson(QAIRON_FILTER)
    def releases = query_qairon("/api/qcli/v1/release", filter_str)
    if (releases.size() > 0) {
        latest_release = releases.max { it.build_num }
        print("found release ${latest_release.id} for build ${build_id} at ${deployment_id}")
        return latest_release
    }
    // Callers expect null result when no match
}

// XXX this probably needs more modernizing
def get_qairon_deployment_ids(service_id) {
    container('qcli') {
      def command = """qcli deployment query '[{"name":"service_id", "op":"eq", "val":"${service_id}"}]'  -f id -o plain"""
      deployment_ids = sh(script: command, returnStdout: true).trim()
    }
    print("get_qairon_deployment_ids")
    print(deployment_ids)
    return deployment_ids.split("\\n")
}

def is_tainted_build(vcs_ref, repo_type) {
    // returns false only in these cases:
    // p4: <stream>@<CL>
    // git: tags/*
    def patterns = [p4: ~/\w+@.\d+$/, git: ~/tags\/.+/]
    return !patterns[repo_type].matcher(vcs_ref).matches()
}

def is_blessed_environment(env) {
    return ["legacy", "prod"].contains(env)
}

def gamelift_alias_exists(deployment_target_id, vcs_id, build) {
    print("gamelift_alias_exists ${deployment_target_id} ${vcs_id}")
    node('gamelift-test') {
        container('gamelift') {
            stage('check gamelift alias exists') {
                def env_vars = []
                def deployment_target = readJSON text: (sh(script: "curl --retry 5 -sS -H 'Accept: application/vnd.api+json' ${QAIRON_ENDPOINT}/api/qcli/v1/deployment_target/${deployment_target_id} ", returnStdout: true).trim())
                print("gamelift_alias_exists got ${deployment_target}")
                def alias_name = "${deployment_target.name}-v${vcs_id.tokenize('@')[1]}"
                print("gamelift_alias_exists alias_name ${alias_name}")
                if (deployment_target.defaults) {
                    def deployment_target_defaults = readJSON text: deployment_target.defaults
                    env_vars = ["AWS_PROFILE=${deployment_target_defaults.spoke_profile}"]
                }
                withEnv(env_vars) {
                    def alias_count = sh(script: "python /opt/gamelift-user/gamelift.py --list-aliases | grep ${alias_name} | wc -l", returnStdout:true).trim() as Integer
                    print("gamelift alias counter: ${alias_name} found ${alias_count}")
                    return alias_count > 0
                }
            }
        }
    }
}

def testflight_version_exists(deployment_target_id, vcs_id, release) {
    print("testflight_version_exists ${deployment_target_id} ${vcs_id}")

    def found = false

    node('testflight-checker') {
        stage('check testflight build exists') {
            def release_artifact = release.release_artifacts.find { it.name.endsWith('.ipa') }
            if (!release_artifact) {
                return false
            }

            def release_info = readJSON text: release_artifact.data
            def iss, key, kid
            container('qcli') {
                iss = sh(script: "qcli aws get_secret_string ${JENKINS_DEPLOYMENT_ID} iss", returnStdout: true).trim()
                key = sh(script: "qcli aws get_secret_string ${JENKINS_DEPLOYMENT_ID} key", returnStdout: true).trim()
                kid = sh(script: "qcli aws get_secret_string ${JENKINS_DEPLOYMENT_ID} kid", returnStdout: true).trim()
            }

            container('testflight-checker') {
                command = $/#!/bin/bash
                    cd /opt/tflt-user
                    set +x
                    TOKEN=$(python make_jwt.py --iss=${iss} --kid ${kid} --aud=appstoreconnect-v1 --alg=ES256 --key="${key}")
                    APP=$(curl --retry 8 -sS -X GET "https://api.appstoreconnect.apple.com/v1/apps?filter%5BbundleId%5D=${release_info.bundle_id}" -H "Authorization: Bearer $${TOKEN}")
                    set -x
                    echo $$APP
                    APP_ID=$(jq -r '.data[].id' <<< $$APP)
                    set +x
                    BUILD=$(curl --retry 8 -sS -X GET "https://api.appstoreconnect.apple.com/v1/builds?filter%5Bversion%5D=${release_info.build_version}&filter%5Bapp%5D=$${APP_ID}" -H "Authorization: Bearer $${TOKEN}")
                    set -x
                    echo $$BUILD
                    BUILD_ID=$(jq -r '.data[].id' <<< $$BUILD)
                    echo $$BUILD_ID
                /$
                def results = sh(script: command, returnStdout: true).trim()
                def build_id = results.substring(results.lastIndexOf("\n") + 1)
                try {
                    UUID uuid = UUID.fromString(build_id);
                    print("check testflight: found ${build_id} for ${release_info.bundle_id} version ${release_info.build_version}")
                    found = true
                } catch (IllegalArgumentException exception) {
                    found = false
                }
            }
        }
    }
    return found
}

def upload_make_engine_artifacts(engine_type, service_id, deployment_id, build_number, target_repos) {
    assert ["build", "bake"].contains(engine_type)
    def collected_data = []
    target_repos.each {
        def metadata_name = "qairon-build-data.txt"

        def subfolders_string = sh(script: "ls ./output || exit 0", returnStdout: true).trim()
        def subfolders = subfolders_string.tokenize('\n')
        subfolders.each { subfolder ->
            def files_string = sh(script: "ls ./output/${subfolder}", returnStdout: true).trim()
            def (file1, file2) = files_string.tokenize('\n')
            def asset_name = file1
            if (file1 == metadata_name) {
                asset_name = file2
            }

            def upload_dir
            def repo_path
            def remote_filename = create_filename_with_bn(asset_name, build_number)
            // TODO - build and bake disagree on whether the upload_path should include the filename or not. this value is passed to qairon as upload_dir
            if (engine_type == "build") {
                upload_dir = "build/${get_path_for_qairon_id(service_id)}"
                repo_path = "${upload_dir}/${remote_filename}"
            } else if (engine_type == "bake") {
                upload_dir = "release/${get_path_for_qairon_id(deployment_id)}/${remote_filename}"
                repo_path = upload_dir
            }

            def local_asset_path = "./output/${subfolder}/${asset_name}"
            def metadata = sh(script: "cat ./output/${subfolder}/${metadata_name} || printf \"\"", returnStdout: true).trim()

            it.module.push(it.repo, local_asset_path, repo_path)
            collected_data += ['upload_dir': upload_dir, 'artifact_name': remote_filename, 'repo_id': it.repo.id, 'metadata': metadata]
        }
    }
    return collected_data
}

def get_path_for_qairon_id(id) {
    return id.replaceAll(':', '/')
}

def get_deployments_for_bin(deployment_target_bin_id, service_id = null) {
    def QAIRON_FILTER
    if (service_id) {
        QAIRON_FILTER = [
            ['name': 'deployment_target_bin_id', 'op': 'eq', 'val': deployment_target_bin_id],
            ['name': 'service_id', 'op': 'eq', 'val': service_id]
        ]
    } else {
        QAIRON_FILTER = [
            ['name': 'deployment_target_bin_id', 'op': 'eq', 'val': deployment_target_bin_id]
        ]
    }
    def filter_str = JsonOutput.toJson(QAIRON_FILTER)
    def deployment_resp = query_qairon("/api/qcli/v1/deployment", filter_str)
    return deployment_resp
}

def query_qairon(api_url, filter) {
    def QAIRON_MAX_PAGE_SIZE = 100
    def curl_cmd = "curl --retry 5 -gsS -H 'Accept: application/vnd.api+json' -G"
    def cmd = "${curl_cmd} ${QAIRON_ENDPOINT}/${api_url}?page[size]=${QAIRON_MAX_PAGE_SIZE} --data-urlencode 'filter[objects]=${filter}'"
    def response_json = readJSON(text: sh(script: cmd, returnStdout: true).trim(), returnPojo: true)
    def response_data = response_json.data
    while (response_json.links.next) {
        cmd = "${curl_cmd} '${response_json.links.next}'"
        response_json = readJSON(text: sh(script: cmd, returnStdout: true).trim(), returnPojo: true)
        response_data += response_json.data
    }
    return response_data
}

def get_artifactory_credentials() {
    def creds
    node('docker-builder') {
        container(name: 'docker-builder') {
            stage('get gradle credentials') {
                def query_artifactory_secret_cmd = $/
                            set +x
                            SECRET_ARN=$$(aws secretsmanager list-secrets --filter '{"Key": "name", "Values": ["artifactory-reader"]}'  | jq -r '.SecretList[]|select(.Name=="artifactory-reader")|.ARN')
                            SECRET_VALUE=$$(aws secretsmanager get-secret-value --secret-id $$SECRET_ARN --version-stage AWSCURRENT | jq -r .SecretString)
                            echo "$$SECRET_VALUE" > gradle.properties
                        /$
                sh script: query_artifactory_secret_cmd
                creds = readFile("gradle.properties")
            }
        }
    }
    return creds
}

def json_to_map(object) {
    if (object != "") {
        map_object = readJSON text: object
    } else {
        map_object = [:]
    }
    return map_object
}


/// git methods

def get_last_author_email(repo_path){
    dir(repo_path){
            GIT_COMMIT_EMAIL = sh (
                script: 'git --no-pager show -s --format=\'%ae\'',
                returnStdout: true).trim()
        }
     return GIT_COMMIT_EMAIL
}


def git_commit_changes(repo_path, credentials, branch, message){
        dir(repo_path){
            sshagent([credentials]) {
                 sh script:"""
                        git add .
                        git commit -m "${message}"
                        """
                }
        }
}

def git_push(repo_path, credentials, branch){
        dir(repo_path){
            sshagent([credentials]) {
                 sh script:"""
                        git push origin ${branch}:${branch}
                        """
                }
        }
}

def git_checkout_on_branch(repo_path, branch, credentials){
        git_create_bitbucket_fingerprint()
        dir(repo_path){
            sshagent([credentials]) {
                sh script:"""
                    git checkout -b ${branch} origin/${branch}
                    git pull
                    """
            }
        }
}

def git_create_bitbucket_fingerprint(){
    sh script: """
               # checking fingerprint of bitbucket.org
               ls ~/.ssh/known_hosts 2>/dev/null || mkdir -p ~/.ssh && ssh-keyscan -t rsa bitbucket.org > ~/.ssh/known_hosts
               """
}

def git_configure_user(repo_path, credentials, username, email){
        dir(repo_path){
            sshagent([credentials]) {
                sh script:"""
                    git config  user.email "${email}"
                    git config  user.name "${username}"
                    """
        }
    }
}

def git_diff_filenames(repo_path){
    dir(repo_path){
        changes = []
        // to make grep's exit code = 0 in a case of no changes, there is a condition with "OR true"
        GIT_CHANGES_LIST = sh (
                script: "git diff --name-status HEAD~1 HEAD | awk '{print \$(NF)}' | { grep .yaml  || true; }",
                returnStdout: true).trim()
        }
     for(line in GIT_CHANGES_LIST.split('\\n')){
        // git diff provides type of change in file like: A, M , D and etc.
        // Easy way - its to split it by space and take second part
        changes.add(line)
     }
    return changes
}

///

def get_helm_namespace(service_desc, deployment_defaults) {
    def helm_release_namespace = deployment_defaults.containsKey("namespace") ? deployment_defaults.namespace : service_desc.stack_id.replaceAll('[^a-zA-Z0-9-]', '-')
    return helm_release_namespace
}

def get_helm_release_name(service_desc, deployment_desc) {
    helm_release_name = ("${service_desc.name}-${deployment_desc.tag}").replaceAll('[^a-zA-Z0-9-]', '-')
    return helm_release_name
}

