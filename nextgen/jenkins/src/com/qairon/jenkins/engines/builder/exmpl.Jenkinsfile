package builders

def doit(service_id, source_repo, source_repo_module, target_repos) {
    node('node-name') {
        source_repo_module.pull(source_repo)
        build_blob()
        target_repos_modules.each {
            it.module.push('artifact_name', it.repo)
        }
        record_build()
    }
}

def build_blob() {
//   NotImplemented
    def do_something_here
}

def record_build() {
// NotImplemented
    def send_to_qairon_record_data
}

return this
