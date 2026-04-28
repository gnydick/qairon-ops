package com.qairon.jenkins.repos
// Input:
//    repo - obj - object from qairon with data to pull and push using this p4 module.
//    vcs_ref - str - changelist number or empty for head.
// ex:
//  repo: {
//   "defaults": { "secret_id": "perforce_credentials", "depot": "astral_stream" },
//   "id": "p4:astral",
//   "name": "astral",
//   "type_id": "p4",
//   "type": "p4",
//   "url": "204.225.145.227:1666"
//  }
//  vcs_ref: "CICD@22160"
//  The vcs_ref can be like this:
//    DL
//    DL@12345
//    DL+12696
//    DL@12345+12696
//  If no @<changelist> is given, @<head changelist> is assumed.
//  The optional +<changelist> is a changelist with shelved files that will be unshelved.
//  The shelf changelist is returned in the environment variables as SHELF.

def pull(repo, vcs_ref, credentials) {
    def stream_name, revision
    (branch_id, shelf_changelist) = vcs_ref.tokenize('+')
    (stream_name, revision) = branch_id.tokenize('@')
    def connect_info = this._initialize(repo, credentials, stream_name, branch_id, shelf_changelist)
    connect_info = this._sync_bootstrap(connect_info, revision)
    return connect_info
}

def _initialize(repo, credentials, stream_name, branch_id, shelf_changelist) {
    def repo_defaults = readJSON text: repo.defaults
    def hostname = sh(script:"hostname", returnStdout:true).trim()
    def p4_client_name = "jenkins-${hostname}-${repo_defaults.depot}-${stream_name}".replace("/", "")
    def p4client_root = "${P4_WS}/${stream_name}"
    def stream_full_path = "${repo_defaults.depot}/${stream_name}"  // e.g. '//astral_stream/DL'

    def p4env = [
      P4PORT: "ssl:${repo.url}",
      P4USER: credentials.username,
      P4DEPOT: repo_defaults.depot,
      P4ROOT: p4client_root,
      P4BOOTSTRAP: "${p4client_root}/build",
      P4CLIENT: p4_client_name,
      P4STREAM: stream_name,
      P4SHELF: shelf_changelist? shelf_changelist: ''
    ]

    dir(p4client_root) {
        p4env["P4TICKET"] = this._create_workspace(p4env, stream_full_path, credentials)
    }

    return [
        env: p4env,
        root_dir: p4client_root
    ]
}

def _create_workspace(settings, stream_path, credentials) {
    print("_create_workspace ${settings}, ${stream_path}")
    withEnv(settings.collect {var -> "${var.key}=${var.value}"}) {
        def client_settings = $/Client: ${settings.P4CLIENT}
Root: ${settings.P4ROOT}
Stream: ${stream_path}
Owner: ${settings.P4USER}
Description: Created by ${settings.P4USER} automation
Options: allwrite clobber nocompress unlocked nomodtime normdir
SubmitOptions: revertunchanged /$
        sh script: "p4 -p ${settings.P4PORT} trust -i ${credentials.ssl}"
        // login twice, first time to update ~/.p4tickets or %USERPROFILE%/p4tickets.txt
        // second time to retrieve the ticket
        def ticket_cmd = $/#!/bin/bash
            set +x
            p4 -u perforce_automation login -ap <<< '${credentials.password}'
        /$
        def ticket_and_stuff = sh (script: ticket_cmd, returnStdout:true).trim()
        def ticket = ticket_and_stuff.tokenize().last()
        def settings_file = "p4settings.txt"
        writeFile(file:settings_file, text: client_settings)
        def login_cmd = $/#!/bin/bash
            set +x
            p4 -u perforce_automation login -a <<< '${credentials.password}'
        /$

        sh script: login_cmd
        sh script: "p4 client -o"
        sh script: "p4 client -i < ${settings_file}"
        sh script: "rm ${settings_file}"
        return ticket
    }
}

// perform sync of bootstrap folder in repo - ASSUME it always "./build" folder in root dir of stream
// ex. of bootstrap folder: //astral_stream/DL/build/...@CL_NUMBER; or latest just: //astral_stream/DL/build/...
def _sync_bootstrap(connect_info, revision) {
    print("p4: sync bootstrap with P4_WS: ${P4_WS}")
    dir (connect_info.env.P4ROOT) {
        withEnv(connect_info.env.collect { var -> "${var.key}=${var.value}" }) {
            def revision_spec = revision ? "@${revision}" : ''
            println("sync workspace stream: ${connect_info.env.P4STREAM} using revision spec '${revision_spec}'")
            sh script:"p4 revert ${connect_info.env.P4ROOT}/..."
            sh script:"p4 sync -f ${connect_info.env.P4BOOTSTRAP}/...${revision_spec}"
            sh script:"p4 clean -e -a -d ${connect_info.env.P4BOOTSTRAP}/..."
            if (revision) {
                connect_info.env.P4REVISION = revision
            } else {
                // https://stackoverflow.com/questions/48814505/how-can-i-look-up-the-latest-change-to-a-perforce-stream
                // create a new client to get the current CL for regular or virtual stream
                tmp_client_name = "tmp_cicd_client_${UUID.randomUUID().toString()}"
                sh script:"p4 client -o -S ${connect_info.env.P4DEPOT}/${connect_info.env.P4STREAM} ${tmp_client_name} | p4 client -i"
                p4changes = sh (script:"p4 -c ${tmp_client_name} changes -m1 -ssubmitted //${tmp_client_name}/...", returnStdout:true).trim()
                sh script:"p4 client -d ${tmp_client_name}"
                connect_info.env.P4REVISION = p4changes.split(' ')[1]
            }
            if(connect_info.env.P4SHELF != '') {
                sh script:"p4 unshelve -f -s ${P4SHELF}"
                // We don't want the unshelved files to be considered as changes that need to be submitted. Therefore
                // revert any changes made by the unshelve in Perforce's records, but keep (-k) the changed files.
                sh script:"p4 revert -k ${connect_info.env.P4ROOT}/..."
            }
            print ("set P4REVISION to ${connect_info.env.P4REVISION}")
        }
    }
    return connect_info
}

def push(service_desc, repo, asset_name, build_num){
    throw new Exception("Not implemented push method for P4 repo type for BBD")
}

// VCS ID handling for p4
// - if changelist isn't specified, include the HEAD changelist for that stream in the response
// - if shelf is specified, include it in the response
// for example:
// DL -> DL@<head changelist>
// DL+SHELF_ID -> DL@<head changelist>+<SHELF_ID>
// DL@changelist -> DL@changelist
// DL@changelist+shelfid -> DL@changelist+shelfid
def get_vcs_id(repo_desc, vcs_id) {
    def p4_vcs_id, changelist_id, stream, shelf_id
    if (vcs_id.contains('@')) {
        (p4_stream, p4_changelist_id, p4_shelf_id) = utility.parse_p4_vcs_id(vcs_id)
    } else {
        def repo_info = utility.get_qairon_repo_info(repo_desc.id)
        node('linux-p4') {
            container('linux-p4') {
                withEnv(['P4_WS=/home/jenkins/p4']) {
                    def connect_info = pull(repo_desc, vcs_id, repo_info.credentials)
                    p4_stream = connect_info.env.P4STREAM
                    p4_changelist_id = connect_info.env.P4REVISION
                    p4_shelf_id = connect_info.env.P4SHELF
                }
            }
        }
    }
    p4_vcs_id = p4_shelf_id && p4_shelf_id.length() > 0 ? "${p4_stream}@${p4_changelist_id}+${p4_shelf_id}" : "${p4_stream}@${p4_changelist_id}"
    return p4_vcs_id.toString()
}

return this