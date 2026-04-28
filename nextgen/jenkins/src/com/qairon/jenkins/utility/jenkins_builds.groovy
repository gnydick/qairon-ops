package com.qairon.jenkins.utility

library("utility_lib@${scm.branches[0].name}")

// queue id is used since it seems to be system global unique
// this._builds: queue id -> name map for waiting builds (which have a queue id but no build id)
this._builds = [:]

// this._active_jobs: name -> array of queue ids
// updated to reflect current state of jenkins when check_build_status is called
// as builds finish, their IDs are removed from the array
this._active_jobs = [:]
// this._completed_builds: array of completed names (unique name, not jenkins job name)
// updated during check_build_status
this._completed_builds = []
this._failed_builds = []
this._start_time = System.currentTimeMillis()
this._cancel_on_error = false;
// number of queued or running jobs
this._active_job_count = 0

boolean init(Map parameters = [:]) {
    this._builds = [:]
    this._active_jobs = [:]
    this._active_job_count = 0
    this._completed_builds = []
    this._failed_builds = []
    this._start_time = System.currentTimeMillis()
    this._cancel_on_error = false;

    if (parameters.cancelOnError) {
        this._cancel_on_error = true
    }
}

boolean is_empty() {
    print("jenkins_builds::is_empty ${this._active_job_count} jobs")
    return this._active_job_count == 0
}

// Map keys:
// name: a unique name for the build within this batch of jobs
// job_name: full path to jenkins job
// parameters: jenkins job parameters
int build(Map parameters) {
    assert parameters.name
    assert parameters.job_name
    def build_id = 0
    try {
        build_id = jenkins_core_api.build(parameters)
        if (build_id) {
            this._builds[build_id] = [name: parameters.name, job_name: parameters.job_name]
            if (!this._active_jobs[parameters.job_name]) {
                this._active_jobs[parameters.job_name] = []
            }
            this._active_jobs[parameters.job_name].add(build_id)
            this._active_job_count += 1
            print("jenkins_builds::build started build for ${parameters.name} job ${parameters.job_name} id: ${build_id}")
            print("jenkins_builds::build ${this._active_job_count} active jobs: ${this._active_jobs.keySet()}")
        } else {
            print("jenkins_builds::build: ${parameters} can't start build")
            if (this._cancel_on_error) {
                print("jenkins_builds::build: stopping builds")
                jenkins_core_api.stop_builds(this._active_jobs, this._start_time, System.currentTimeMillis())
            }
        }
    } catch (e) {
        print("jenkins_builds::build: ${parameters} caught exception: ${e}")
        if (this._cancel_on_error) {
            print("jenkins_builds::build: stopping builds")
            jenkins_core_api.stop_builds(this._active_jobs, this._start_time, System.currentTimeMillis())
        }
    }
    return build_id
}

// returns
// [
//    "waiting": [ <name>: <queue id>, ... ]
//    "running": [ <name>: <queue id>, ... ]
//    "completed": [ <name>: <queue id>, ... ]
//    "newly_completed": [ <name>, <name> ... ]
// ]
def check_build_status() {
    print("jenkins_builds::check_build_status: active_job_count: ${this._active_job_count}")
    def rtn = [
            waiting: [:],
            running: [:],
            completed: [:],
            failed: [:],
            newly_completed: [],
            newly_failed: [] ]
    def build_status = jenkins_core_api.list_builds(this._active_jobs, this._start_time, System.currentTimeMillis())

    def handle_success = { build ->
        def build_rec_name = this._builds[build.queue_id].name
        rtn.completed[build_rec_name] = build.queue_id
        if (!this._completed_builds.contains(build_rec_name)) {
            rtn.newly_completed.add(build_rec_name)
            this._completed_builds.add(build_rec_name)
            this._active_job_count -= 1
            print("jenkins_builds::check_build_status: build succeeded for ${build_rec_name} job ${this._builds[build.queue_id].job_name} id: ${build.queue_id}")
            print("jenkins_builds::check_build_status: decremented active_job_count, now ${this._active_job_count}")
        }
    }

    def handle_failed = { build ->
        def build_rec_name = this._builds[build.queue_id].name
        rtn.failed[build_rec_name] = build.queue_id
        if (!this._failed_builds.contains(build_rec_name)) {
            rtn.newly_failed.add(build_rec_name)
            this._failed_builds.add(build_rec_name)
            this._active_job_count -= 1
            print("jenkins_builds::check_build_status: build failed for ${build_rec_name} job ${this._builds[build.queue_id].job_name} id: ${build.queue_id}")
            print("jenkins_builds::check_build_status: decremented active_job_count, now ${this._active_job_count}")
        }
    }

    build_status.each { b ->
        if (this._builds.containsKey(b.queue_id)) {
            def build_rec_name = this._builds[b.queue_id].name
            if (b.result) {
                this._active_jobs[b.job_name] -= b.queue_id
                if (b.result == "SUCCESS") {
                    handle_success(b)
                } else {
                    handle_failed(b)
                }
            } else if (b.id) {
                rtn.running[build_rec_name] = b.queue_id
            } else {
                rtn.waiting[build_rec_name] = b.queue_id
            }
        }
    }

    if (rtn.newly_failed.size() && this._cancel_on_error) {
        def stopped_builds = jenkins_core_api.stop_builds(this._active_jobs, this._start_time, System.currentTimeMillis())
        stopped_builds.each { b ->
            handle_failed(b)
            rtn.running -= [(this._builds[b.queue_id].name):b.queue_id]
        }
    }

    assert(this._active_job_count > -1)
    return rtn
}

return this