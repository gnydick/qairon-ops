import groovy.transform.Field

@Field
def test_job_name = "CICD-Tests/sleeper"
// integration tests for jenkins_builds.groovy
// test 1 - start a job. wait for complete. at this point, check the arrays.
def all_tests = [
    run_one_job: { jb ->
        def build_name = "test1-build1"
        def job_name = test_job_name
        jb.init()
        jb.build(name:build_name,
            job_name:job_name,
            parameters:['SLEEP_DURATION':'5'])
        def builds = wait_for_jobs(jb, 60)
        assert(builds.waiting.size() == 0)
        assert(builds.running.size() == 0)
        assert(builds.newly_completed.size() == 1)
        assert(builds.newly_completed[0] == build_name)
        assert(jb._active_jobs[job_name].size() == 0)
        assert(jb._completed_builds.size() == 1)
    },

    // test2 - start a long job. wait for complete with short timeout. check the arrays. then wait again, check the arrays.
    long_job_short_timeout: { jb ->
        def build_name = "test2-build1"
        def job_name = test_job_name
        jb.init()
        jb.build(name:build_name,
            job_name:job_name,
            parameters:['SLEEP_DURATION':'30'])

        def builds = wait_for_jobs(jb, 10)
        assert(builds.completed.size() == 0)
        assert(builds.newly_completed.size() == 0)

        builds = wait_for_jobs(jb, 45)
        assert(builds.newly_completed.size() == 1)
        assert(builds.waiting.size() == 0)
        assert(builds.running.size() == 0)
        assert(builds.newly_completed[0] == build_name)
        assert(jb._active_jobs[job_name].size() == 0)
        assert(jb._completed_builds.size() == 1)
    },

    // test3 - start a long job and a short job
    // wait for complete for the short job, short job should be in newly_completed list, log job should be running.
    // wait for the long job to complete, long job should be in newly_completed list, nothing running
    short_job_long_job: { jb ->
        def build_name1 = "test3-build1"
        def build_name2 = "test3-build2"
        def job_name = test_job_name
        jb.init()
        jb.build(name:build_name1,
            job_name:job_name,
            parameters:['SLEEP_DURATION':'5'])
        jb.build(name:build_name2,
            job_name:job_name,
            parameters:['SLEEP_DURATION':'60'])

        print("wait for first job")
        def builds = wait_for_jobs(jb, 30)
        assert(builds.completed.size() == 1)
        assert(builds.running.size() == 1)
        assert(!jb.is_empty())
        assert(builds.newly_completed.size() == 1)
        assert(builds.newly_completed[0] == build_name1)

        print("wait for second job")
        builds = wait_for_jobs(jb, 60)
        assert(builds.newly_completed.size() == 1)
        assert(builds.newly_completed[0] == build_name2)
        assert(builds.waiting.size() == 0)
        assert(builds.running.size() == 0)
        assert(jb._active_jobs[job_name].size() == 0)
        assert(jb._completed_builds.size() == 2)
        assert(jb.is_empty())
    },

    // test 4 - error handling
    // start two jobs, one will fail
    fail_one_job: { jb ->
        def build_name1 = "test4-build1"
        def build_name2 = "test4-build2"
        def job_name = test_job_name
        jb.init()
        jb.build(name:build_name1,
            job_name:job_name,
            parameters:['SLEEP_DURATION':'5'])
        jb.build(name:build_name2,
            job_name:job_name,
            parameters:['SLEEP_DURATION':'not a number'])

        print("wait for first job")
        def builds = wait_for_jobs(jb, 30)
        assert(builds.newly_failed.size() == 1)
    },

    // test 5 - error handling
    // start 3 jobs, one will fail
    fail_one_of_three: { jb ->
        def build_name1 = "test5-build1"
        def build_name2 = "test5-build2"
        def build_name3 = "test5-build3"
        def job_name = test_job_name
        jb.init(cancelOnError:true)
        jb.build(name:build_name1,
            job_name:job_name,
            parameters:['SLEEP_DURATION':'90'])
        jb.build(name:build_name2,
            job_name:job_name,
            parameters:['SLEEP_DURATION':'95'])
        jb.build(name:build_name3,
            job_name:job_name,
            parameters:['SLEEP_DURATION':'will fail'])

        print("wait for first job")
        def builds = wait_for_jobs(jb, 30)
        assert(builds.newly_failed.size() == 3)
        assert(builds.running.size() == 0)
    }
]

// check for waiting jobs, sleep for intervals of <sleep_increment> until jobs are found or <timeout> is reached.
def wait_for_jobs(jb, timeout, sleep_increment = 60) {
    if (timeout < sleep_increment) {
        sleep_increment = timeout
    }
    sleep_duration = 0
    job_status = jb.check_build_status()
    while (job_status.newly_completed.size() == 0 &&
           job_status.newly_failed.size() == 0
           && sleep_duration < timeout) {
        sleep(sleep_increment)
        sleep_duration += sleep_increment
        job_status = jb.check_build_status()
    }
    return job_status
}


node('default') {
    container('qcli') {
        checkout scm
        def module_path = "${env.WORKSPACE}/nextgen/jenkins/src/com/qairon/jenkins/utility/jenkins_builds.groovy"
        def passed = []
        def failed = []

        all_tests.each { k, v ->
            def eng = load(module_path)
            print("Running ${k}")
            try {
                v.call(eng)
                passed.add(k)
            } catch(e) {
                print("Test ${k} failed: ${e}")
                failed.add(k)
            }
        }
        print("Done! Passed: ${passed}, failed: ${failed}")
        assert(failed.size() == 0)
    }
}