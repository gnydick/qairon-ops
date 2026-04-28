import com.qairon.jenkins.configs.BuildConfig

def doit(service_desc, source_repo, source_repo_module, target_repo_mapping, build_args) {


    def service_id = service_desc.id
    def build_id_no = env.BUILD_NUMBER
    node('default') {
        def cfg = this.load_config(service_desc, build_id_no)
        def defaults = readJSON text: service_desc.defaults
        def svc_name = service_desc.name
        def module_dir = defaults['build']['module_dir']

        this.checkout(source_repo_module, source_repo)
        dir("$svc_name/$module_dir") {
            def cmd = $/
python setup.py bdist_wheel
/$
            def build_output = sh(script: cmd, returnStdout: true).trim()
            target_repo_mapping.each { target_repo ->
                def target_id = target_repo.repo.id
                this.upload_artifacts(target_id, target_repo, build_output, cfg.target.uri)
            }


            this.record_build(service_id, build_id_no)
        }
    }
}

def upload_artifacts(target_id, repo, src_location, dst_location) {
    container(name: 'aws-cli') {
        stage("upload in ${target_id}") {
            repo.module.push(repo.repo, src_location, dst_location)
        }
    }
}

def load_config(service_desc, tag) {
    BuildConfig cfg = new BuildConfig(service_desc, tag)
    return cfg
}
