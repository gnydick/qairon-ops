package com.qairon.jenkins

@Library('jenkins')
import com.qairon.jenkins.repos.Repo

node('default') {
    skipDefaultCheckout()
    container('qcli') {
        stage('test') {
            checkout scm
            def repo = new Repo("my main", "git@github.com:gnydick/qairon", "creds");
            def name = repo.getRepoName()
            println(name);
        }
    }
}

