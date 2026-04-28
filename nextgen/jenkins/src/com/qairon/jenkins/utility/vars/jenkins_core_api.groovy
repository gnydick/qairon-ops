package com.qairon.jenkins.utility.vars
import com.cloudbees.groovy.cps.NonCPS
import hudson.model.labels.LabelAtom
import hudson.model.queue.ScheduleResult
import hudson.slaves.Cloud.CloudState

// return the items in the build queue, optionally filtered by the build label
@NonCPS
def get_queued_items(label) {
    def queued_items = []
    Jenkins.getActiveInstance().queue.items.each { item ->
        if (!label) {
            queued_items.add(item)
        } else if (label == item.getAssignedLabel().getName()) {
            queued_items.add(item)
        }
    }
    return queued_items.sort { a, b -> a.getInQueueSince() <=> b.getInQueueSince() }
}

// find a cloud that can provision for the specified label
@NonCPS
def find_cloud(label) {
    hudson.model.labels.LabelAtom label_atom = new hudson.model.labels.LabelAtom(label)
    return label_atom.getClouds().first()
}

// find all the computers that can build the specified label
@NonCPS
def find_computers(label) {
    def found_computers = []
    Jenkins.getActiveInstance().computers.each { computer ->
        computer.getNode().getAssignedLabels().each { l ->
            if (l.name == label) {
                found_computers.add(computer)
            }
        }
    }
    return found_computers
}

// add a job to the build queue
int build(Map parameters) {
    print("jenkins_core_api::build ${parameters}")
    def job = jenkins.model.Jenkins.instance.getItemByFullName(parameters.job_name)
    if (!job) {
        print("jenkins_core_api::build no job by name ${parameters.job_name}")
        return
    }
    print("jenkins_core_api::build starting build for job ${job.getName()} - ${job.getFullName()} - ${job.getDisplayName()} - ${job.getFullDisplayName()} - ${job.getShortUrl()} - ${job.getUrl()}")

    def paramsAction
    if (parameters.parameters) {
        def job_params = []
        parameters.parameters.each { name, value ->
            print("jenkins_core_api::build: adding parameter ${name} : ${value}")
            job_params += new StringParameterValue(name, value)
        }
        paramsAction = new ParametersAction(job_params)
    }

    def cause = new hudson.model.Cause.UpstreamCause(currentBuild.getRawBuild())
    def causeAction = new hudson.model.CauseAction(cause)
    def quiet_period = 5
    if (params.quiet_period) {
        quiet_period = params.quiet_period
    }
    def item = hudson.model.Hudson.instance.queue.schedule2(job, quiet_period, causeAction, paramsAction)
    if (item instanceof ScheduleResult.Created && item.isCreated()) {
        print("jenkins_core_api::build returning ${item.getCreateItem().getId()}")
        return item.getCreateItem().getId()
    } else {
        // schedule2 can return ScheduleResult.Existing or ScheduleResult.Refused, both of which we will treat as an error
        throw new Exception("jenkins_core_api::build - build not created, expecting ScheduleResult.Created, schedule2 returns ${item.getClass()}")
    }
}

// list_builds:
// given a map of job name -> [ queue id array ] and a time window, return the status of those builds.
// if queue id array is not provided, return all builds for that job during the window.
def list_builds(jobs, start_time, end_time) {
    def build_status = []
    print("jenkins_core_api::list_builds ${jobs}}")
    jobs.each { name, queue_ids ->
        def job = jenkins.model.Jenkins.instance.getItemByFullName(name)
        def builds = job.getBuilds().byTimestamp(start_time, end_time)
        print("jenkins_core_api::list_builds found ${builds.size()} recent builds for ${name}")
        builds.each { build ->
            if (!queue_ids || queue_ids.contains(build.getQueueId())) {
                build_status.add([
                        queue_id: build.getQueueId(),
                        job_name: name,
                        id      : build.getId(),
                        result  : build.getResult() ? build.getResult().toString() : null,
                        url     : build.getAbsoluteUrl()])
            }
        }
    }
    print("jenkins_core_api::list_builds returns ${build_status}")
    return build_status
}

// given a map of job name -> [ queue id array ] and a time window, stop those builds,
// and return a list of stopped jobs
def stop_builds(jobs, start_time, end_time) {
    def stop_status = []
    print("jenkins_core_api::stop_builds ${jobs}}")

    // 1. remove items from the queue
    Jenkins.getActiveInstance().queue.items.each { item ->
        jobs.each { name, queue_ids ->
            if (item.getId() in queue_ids) {
                print("jenkins_core_api::stop_builds cancelling queued item: ${name} ${item.getId()}")
                Jenkins.getActiveInstance().queue.cancel(item.task)
                stop_status.add([
                        queue_id: item.getId(),
                        job_name: item.getDisplayName(),
                        url     : item.getUrl()])
            }
        }
    }

    // 2. cancel running builds
    jobs.each { name, queue_ids ->
        def job = jenkins.model.Jenkins.instance.getItemByFullName(name)
        def builds = job.getBuilds().byTimestamp(start_time, end_time)
        builds.each { build ->
            if (queue_ids.contains(build.getQueueId()) && build.isBuilding()) {
                print("jenkins_core_api::stop_builds - stopping build ${build.getQueueId()}")
                build.doStop()
                stop_status.add([
                        queue_id: build.getQueueId(),
                        job_name: name,
                        id      : build.getId(),
                        result  : build.getResult() ? build.getResult().toString() : null,
                        url     : build.getAbsoluteUrl()])
            }
        }
    }
    print("jenkins_core_api::stop_builds stopped ${stop_status}")
    return stop_status
}

// given job name and queue id, return the rawBuild
// start time included to speed up the getBuilds() call
def get_raw_build(name, queue_id, start_time) {
    def end_time = System.currentTimeMillis()
    def job = jenkins.model.Jenkins.instance.getItemByFullName(name)
    def builds = job.getBuilds().byTimestamp(start_time, end_time)
    for (i = 0; i < builds.size(); i++) {
        def build = builds[i]
        if (queue_id == build.getQueueId()) {
            print("jenkins_core_api::get_raw_build for ${name} queue_id ${queue_id}, returning ${build}")
            return build
        }
    }
}

def stop_builds(builds) {
    print("jenkins_core_api::stop_builds(${builds})")
    for (job in jenkins.model.Jenkins.instance.items) {
        for (build in job.builds) {
            if (build.isBuilding() && builds.contains(build.getQueueId())) {
                print("jenkins_core_api::stop_builds stop this build: ${build}")
                build.doStop()
            }
        }
    }
}