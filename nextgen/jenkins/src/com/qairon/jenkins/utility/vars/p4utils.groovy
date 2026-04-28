// p4utils.groovy
// run these functions on a p4-client:
/*
node('linux-p4') {
    def credentials
    container ('aws-cli') {
        credentials = util.get_secret_string(...)
    }
    container('linux-p4') {
        checkout scm
        p4_module = load(env.WORKSPACE + "/nextgen/jenkins/src/com/qairon/jenkins/repos/p4.Jenkinsfile")
        connect_info = p4_module.pull(repo, params.STREAM, credentials)
        withEnv(connect_info.env.collect {var -> "${var.key}=${var.value}"}) {
            p4utils.delete_pending_changelists(params.DEPOT, params.STREAM, params.P4_WORKSPACE, env.P4_WS)
        }
    }
}
*/

package com.qairon.jenkins.utility.vars

def p4_shell_functions() {
    def funcs =
$/
function revert_opened_files() {
    CLIENT=$$1
    OPENED=$$(p4 opened -C $${CLIENT} -m1 2>/dev/null)
    if [[ "$${OPENED}" ]]
    then
    p4 -c $${CLIENT} revert -a
    fi
}

function delete_pending_changelists() {
    CLIENT=$$1
    PENDING=$$(p4 changes -m 1 -c $${CLIENT} 2>/dev/null)
    if [[ "$${PENDING}" ]]
    then
    p4 -Ztag -F "%change%" changes -s pending -c $${CLIENT} | while read CHANGE
    do
        p4 -Ztag -Mj describe -s -S $${CHANGE}
        p4 -c $${CLIENT} revert -c $${CHANGE} //...
        p4 -c $${CLIENT} shelve -d -c $${CHANGE}
        p4 -c $${CLIENT} change -d $${CHANGE}
    done
    fi
}
/$
    return funcs
}


def list_client_workspaces(username, workspace_age_in_days, workspace_prefix) {
    def sed_regex = '1s/^/[/;$!s/$/,/;$s/$/]/'
    cmd = $/#!/bin/bash
    DT=$$(date --date="${workspace_age_in_days} days ago" +%s)
    p4 -ztag -Mj clients -u ${username} | sed '${sed_regex}' | \
        jq "[.[] | select ((.Access|tonumber) < $${DT})| .Access |= (tonumber|todate) | .Update |= (tonumber|todate)]" | \
        jq '[.[] | select (.client | startswith("${workspace_prefix}"))]'
    /$
    print(cmd)
    sh script: cmd
}

def delete_client_workspaces(depot, stream, local_root_dir, username, workspace_age_in_days, workspace_prefix) {
    def sed_regex = '1s/^/[/;$!s/$/,/;$s/$/]/'
    cmd = $/#!/bin/bash
${p4_shell_functions()}
DT=$$(date --date="${workspace_age_in_days} days ago" +%s)
CLIENTS=$$(p4 -ztag -Mj clients -u ${username} | sed '${sed_regex}' | \
    jq "[.[] | select ((.Access|tonumber) < $${DT})| .Access |= (tonumber|todate) | .Update |= (tonumber|todate)]" | \
    jq '[.[] | select (.client | startswith("${workspace_prefix}"))]' | \
    jq -r ".[].client")
for CLIENT in $${CLIENTS}
do
    echo "attempting delete on $${CLIENT}"
    set +e
    revert_opened_files "$${CLIENT}"
    delete_pending_changelists "$${CLIENT}"
    p4 client -d $${CLIENT}
done
/$
    print(cmd)
    sh script: cmd
}

def delete_client_workspace(depot, stream, client_workspace, local_root_dir) {
    cmd = $/#!/bin/bash
${p4_shell_functions()}
revert_opened_files "${client_workspace}"
delete_pending_changelists "${client_workspace}"
p4 client -d ${client_workspace}
/$
    print(cmd)
    sh script: cmd
}