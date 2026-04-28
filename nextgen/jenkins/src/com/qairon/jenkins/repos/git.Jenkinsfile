package repos


def pull(repo, branch) {
    def defaults = readJSON text: repo.defaults
    def connect_info = [:]
//  scmVars: {GIT_BRANCH=origin/main, GIT_COMMIT=..., GIT_PREVIOUS_COMMIT=..., GIT_PREVIOUS_SUCCESSFUL_COMMIT=..., GIT_URL=git@bitbucket.org:imvu/....git}
    def scmVars = checkout changelog: false, poll: false,
            scm: [$class                           : 'GitSCM', branches: [[name: branch]],
                  doGenerateSubmoduleConfigurations: false,
                  submoduleCfg                     : [],
                  userRemoteConfigs                : [
                          [credentialsId: defaults.jenkins.ssh, url: repo.url]]]
//     TODO: do we need this env vars? or let it be empty?
    connect_info.env = [:]
    connect_info.scmVars = scmVars
    connect_info.root_dir = sh(script: "pwd", returnStdout: true).trim()
    return connect_info
}

def pull(repo, branch, credentials) {
    pull(repo, branch)
}

def get_vcs_id(repo_desc, vcs_id) {
    return vcs_id
}


return this


