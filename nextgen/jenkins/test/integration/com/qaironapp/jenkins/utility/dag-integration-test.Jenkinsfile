def all_tests = [

    // test DAG with 1 job
    test_dag_complete_one_job: { engine ->
        def test_job_name = "CICD-Tests/sleeper"
        dag = [ targets:
            [ leaf1: [ type: 'jenkins', jenkins_job:test_job_name, job_parameters: [ SLEEP_DURATION: "10" ] ] ]
        ]
        engine.init(document: dag, release_branch:'fake-main')
        def start_time = System.currentTimeMillis()
        engine.run(target: 'leaf1')
        def end_time = System.currentTimeMillis()
        assert(end_time > start_time + 30 * 1000)   // engine will take at least 30 seconds to complete
    },

    // test dag with single job failure
    test_dag_fail_one_job: { engine ->
        def test_job_name = "CICD-Tests/sleeper"
        dag = [ targets:
            [ leaf1: [ type: 'jenkins', jenkins_job:test_job_name, job_parameters: [ SLEEP_DURATION: "not-a-number" ] ] ]
        ]
        engine.init(document: dag, release_branch:'fake-main')
        def start_time = System.currentTimeMillis()
        def end_time
        try {
            engine.run(target: 'leaf1')
        } catch (e) {
            // engine.run() will throw an exception when it detects the failed sleep() job
            end_time = System.currentTimeMillis()
        }
        print("elapsed: ${end_time - start_time}")
        assert(end_time > start_time + 30 * 1000)   // engine will take at least 30 seconds to complete
    },

    // test dag that fails a single job while a batch is running
    test_dag_fail_during_batch: { engine ->
        def test_job_name = "CICD-Tests/sleeper"
        dag = [ targets: [
                leaf1: [ type: 'jenkins', jenkins_job:test_job_name, job_parameters: [ SLEEP_DURATION: "10" ] ],
                leaf2: [ type: 'jenkins', jenkins_job:test_job_name, job_parameters: [ SLEEP_DURATION: "120" ] ],
                will_fail: [ type: 'jenkins', jenkins_job:test_job_name, job_parameters: [ SLEEP_DURATION: "not-a-number" ], depends:['leaf1'] ],
                parent_node: [ depends:['leaf2','will_fail'] ],
            ]
        ]
        engine.init(document: dag, release_branch:'fake-main')
        def start_time = System.currentTimeMillis()
        def end_time
        def builds = []
        try {
            engine.run(target: 'parent_node')
        } catch (e) {
            // engine will throw exception
            end_time = System.currentTimeMillis()
            builds = jenkins_core_api.list_builds([test_job_name], start_time, end_time)
        }
        assert(end_time > start_time + 30 * 1000) // engine will take 30 seconds to complete first poll
        assert(end_time < start_time + 90 * 1000) // leaf1 will be completed in first polling interval, next job will fail during 2nd interval
        assert(builds.size() == 3)
        builds.each { b -> assert(b.result in ['FAILURE', 'SUCCESS', 'ABORTED']) }
    },

    // test a batch of jobs, with one invalid job path
    test_dag_fail_invalid_job: { engine ->
        def test_job_name = "CICD-Tests/sleeper"
        dag = [ targets: [
            leaf1: [ type: 'jenkins', jenkins_job:test_job_name, job_parameters: [ SLEEP_DURATION: "10" ] ],
            leaf2: [ type: 'jenkins', jenkins_job:test_job_name, job_parameters: [ SLEEP_DURATION: "15" ] ],
            leaf3: [ type: 'jenkins', jenkins_job:"not-a-real-job" ],
            parent: [ depends: [ 'leaf1', 'leaf2', 'leaf3' ] ]
        ] ]
        engine.init(document: dag, release_branch:'fake-main')
        def start_time = System.currentTimeMillis()
        def end_time
        def builds = []
        try {
            engine.run(target: 'parent')
        } catch (e) {
            // engine.run() will throw an exception when it detects the failed sleep() job
            end_time = System.currentTimeMillis()
            builds = jenkins_core_api.list_builds([test_job_name], start_time, end_time)
        }
        print("elapsed: ${end_time - start_time}")
        assert(end_time)
        assert(builds.size() == 0) // no builds will be started
    },

    test_dag_fail_duplicate_job: { engine ->
        def test_job_name = "CICD-Tests/sleeper"
        dag = [ targets: [
            leaf1: [ type: 'jenkins', jenkins_job:test_job_name, job_parameters: [ SLEEP_DURATION: "10" ] ],
            leaf2: [ type: 'jenkins', jenkins_job:test_job_name, job_parameters: [ SLEEP_DURATION: "10" ] ],
            parent: [ depends: [ 'leaf1', 'leaf2', 'leaf3' ] ]
        ] ]
        engine.init(document: dag, release_branch:'fake-main')
        def start_time = System.currentTimeMillis()
        def end_time
        def builds = []
        try {
            engine.run(target: 'parent')
        } catch (e) {
            end_time = System.currentTimeMillis()
            builds = jenkins_core_api.list_builds([test_job_name], start_time, end_time)
        }
        assert(end_time)
        assert(builds.size() == 0) // no builds will be started
    },

    test_dag_fail_cleanup_running_jobs: { engine ->
        def test_job_name = "CICD-Tests/sleeper"
        dag = [ targets: [
            j1: [ type: 'jenkins', jenkins_job:test_job_name, job_parameters: [ SLEEP_DURATION: "10" ] ],
            j2: [ type: 'jenkins', jenkins_job:test_job_name, job_parameters: [ SLEEP_DURATION: "45" ] ],
            j3: [ type: 'jenkins', jenkins_job:'not-a-real-job', depends: [ 'j2' ] ],
            parent: [ depends: [ 'j1', 'j2', 'j3' ] ]
        ] ]
        engine.init(document: dag, release_branch:'fake-main')
        def start_time = System.currentTimeMillis()
        def end_time
        def builds = []
        try {
            engine.run(target: 'parent')
        } catch (e) {
            end_time = System.currentTimeMillis()
            builds = jenkins_core_api.list_builds([test_job_name], start_time, end_time)
        }
        // should fail after j2 finishes, so at least 60 seconds
        assert(end_time > start_time + 60 * 1000)
        assert(end_time < start_time + 90 * 1000)
        assert(builds.size() == 2)
        builds.each { b -> assert(b.result == 'SUCCESS') }
    },

    test_dag_fail_abort_running_jobs: { engine ->
        def test_job_name = "CICD-Tests/sleeper"
        dag = [ targets: [
            j1: [ type: 'jenkins', jenkins_job:test_job_name, job_parameters: [ SLEEP_DURATION: "10" ] ],
            j2: [ type: 'jenkins', jenkins_job:test_job_name, job_parameters: [ SLEEP_DURATION: "45" ] ],
            j3: [ type: 'jenkins', jenkins_job:'not-a-real-job', depends: [ 'j1' ] ],
            parent: [ depends: [ 'j1', 'j2', 'j3' ] ]
        ] ]
        engine.init(document: dag, release_branch:'fake-main')
        def start_time = System.currentTimeMillis()
        def end_time
        def builds = []
        try {
            engine.run(target: 'parent')
        } catch (e) {
            end_time = System.currentTimeMillis()
            builds = jenkins_core_api.list_builds([test_job_name], start_time, end_time)
        }
        // should fail after j1 finishes, but while j2 is running, so at least 30 seconds
        status = [ SUCCESS:0, ABORTED:0 ]
        print(builds)
        assert(end_time > start_time + 30 * 1000)
        assert(end_time < start_time + 60 * 1000)
        assert(builds.size() == 2)
        builds.each { b -> status[b.result]++ }
        assert status.SUCCESS == 1
        assert status.ABORTED == 1
    }
]

node('default') {
    container('qcli') {
        checkout scm
        def module_path = "${env.WORKSPACE}/nextgen/jenkins/src/com/qairon/jenkins/utility/dag.groovy"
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
