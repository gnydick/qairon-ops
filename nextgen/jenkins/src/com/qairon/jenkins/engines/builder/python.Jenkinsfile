package com.qairon.jenkins.engines.builder

library("utility_lib@${scm.branches[0].name}")
import com.qairon.jenkins.configs.BuildConfig
import com.qairon.jenkins.configs.Config


def doit(service_desc, source_repo, source_repo_module, target_repo_mapping, build_args) {
    def build_id     = env.BUILD_NUMBER

    node('default') {
        def cfg = this.load_config(service_desc, build_id)
        this.checkout(source_repo_module, source_repo)

        target_repo_mapping.each { target_repo ->
            def target_id = target_repo.repo.id
            def build_ops = build_params_for_target(cfg.service_defaults, target_id)

            def build_output = this.python_packaging(cfg, target_id, build_ops)
            this.upload_artifacts(target_id, target_repo, build_output, cfg.target.uri)
        }
        this.record_build(cfg)

        cleanup(cfg)
    }
}


def load_config(service_desc, tag) {
    BuildConfig cfg = new BuildConfig(service_desc, tag)
    return cfg
}

def checkout(source_repo_module, source_repo) {
    container(name: 'qcli') {
        stage(name: 'checkout') {
            scmVars = source_repo_module.pull(source_repo, params.RELEASE_BRANCH)
        }
    }
}

def build_params_for_target(desc, target) {
    def build_ops = readJSON text:'{}'
    println("Build desc: $desc")
    if (desc['build_output_params']) {
        println("Picking configuration for target: "+target)
        if (desc.build_output_params[target])
            build_ops = desc.build_output_params[target]
    }
    return build_ops
}


def python_packaging(BuildConfig cfg, target_id, build_ops) {
    def build_dir       = build_ops["python_build_dir"] ?: './'
    def build_type      = build_ops["python_build_type"] ?: 'bdist_wheel'
    def output_location = build_ops["python_build_output"] ?: "${build_dir}/dist/"
    def build_target           = cfg.service_desc.name

    container(name: 'qcli') {
        stage("python packaging ${target_id}") {
            def command = $/
                            (cd ${build_dir} && python setup.py ${build_target} ${build_type})
                        /$
            sh script: command
        }
    }
    return output_location
}

def upload_artifacts(target_id, repo, src_location, dst_location) {
    container(name: 'aws-cli') {
        stage("upload in ${target_id}") {
            repo.module.push(repo.repo, src_location, dst_location)
        }
    }
}


def record_build(BuildConfig cfg) {
    def service_id = cfg.service_desc.id
    def build_id = cfg.tag
    container(name: 'qcli') {
        stage('record build') {
            def result = sh(script: $/qcli build create $service_id ${build_id} ${params.RELEASE_BRANCH}/$, returnStdout: true).trim()
        }
    }
}


def cleanup(Config cfg) {
    container(name: 'qcli') {
        stage(name: 'cleanup') {
            dir(cfg.dir.temp) {
                deleteDir()
            }
        }
    }
}


return this
