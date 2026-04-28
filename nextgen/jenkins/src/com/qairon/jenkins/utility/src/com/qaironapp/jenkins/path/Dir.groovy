package com.qairon.jenkins.utility.src.com.qairon.jenkins.path


class Dir {
    String temp;
    String work;

    Dir(deployment_desc) {
        setDir(this.get_path_for_qairon_id(deployment_desc.id))
    }

    @NonCPS
    def get_path_for_qairon_id(id) {
        return id.replaceAll(':', '/')
    }

    @NonCPS
    def setDir(dir) {
        this.temp = dir
        this.work = dir
    }
}
