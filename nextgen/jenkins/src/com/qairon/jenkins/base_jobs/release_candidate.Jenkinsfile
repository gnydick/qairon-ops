@Library('utility_lib') _

def repo_info
stage('get repo info') {
    repo_info = utility.get_qairon_repo_info("p4:astral")
}

node('linux-p4') {
    container('linux-p4') {
        withEnv(['P4_WS=/home/jenkins/p4']) {
            def connect_info
            stage('Get repo connect info') {
                checkout scm
                connect_info = utility.get_p4_connect_info(repo_info.repo, repo_info.credentials, "DL")
            }
            stage('Run the release candidate script') {
                withEnv(connect_info.env.collect {var -> "${var.key}=${var.value}"}) {
                    command = $/
                        chmod +x ${P4ROOT}/build/release_candidate/release_candidate.sh
                        ${P4ROOT}/build/release_candidate/release_candidate.sh
                    /$
                    sh command
                }
            }
        }
    }
}
