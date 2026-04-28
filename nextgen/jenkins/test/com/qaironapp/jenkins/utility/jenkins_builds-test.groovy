import org.junit.Test.*
import groovy.json.JsonSlurper
import groovy.test.GroovyTestCase

class JenkinsBuildsTests extends GroovyTestCase {

    Object get_module(Binding additional_bindings = null) {
        def module_path = "../src/com/qairon/jenkins/utility/jenkins_builds.groovy"
        Binding b = new Binding()
        // stub the library include
        b.scm = [ branches: [ [ name: "some-branch-name"] ] ]
        b.library = {}
        b.jenkins_core_api = [
            build:  { Map params -> return 1 },
            list_builds: { Map params, Long start_time, Long end_time -> return [] },
            stop_builds: { Map params, Long start_time, Long end_time -> return [] }
        ]

        if (additional_bindings) {
            additional_bindings.variables.each { n, v ->
                b.setVariable(n, v)
            }
        }

        def script = new GroovyShell(b).parse( new File( module_path ) )
        return script.run()
    }

    void test_init() {
        def jbo = get_module()
        jbo.init()
        assert jbo._completed_builds.size() == 0
    }

    void test_is_empty() {
        def jbo = get_module()
        jbo.init()
        assert jbo.is_empty()
    }

    void test_build_empty_queue() {
        def jbo = get_module()
        def job_params = [name: 'job1', job_name: 'jenkins_job_path']
        jbo.init()
        def jobid = jbo.build(job_params)
        assert jobid
        assert !jbo.is_empty()
    }

    void test_check_build_status_one_running_job() {
        def job_name = 'job1'
        def queue_id = 100
        def job_params = [name: job_name, job_name: 'jenkins_job_path']
        Binding b = new Binding()
        def mock_job = [
            queue_id: queue_id,
            job_name:'jenkins_job_path',
            id: 12345,
            result: null,
            url: 'http://fake'
        ]
        b.jenkins_core_api = [
            build:  { Map params -> return queue_id },
            list_builds: { Map params, Long start_time, Long end_time -> return [ mock_job ] }
        ]
        def jbo = get_module(b)
        jbo.init()
        def jobid = jbo.build(job_params)
        def job_stats = jbo.check_build_status()
        assert job_stats['running'][job_name] == queue_id
    }

    void test_check_build_status_one_completed_job() {
        def job_name = 'job1'
        def queue_id = 100
        def job_params = [name: job_name, job_name: 'jenkins_job_path']
        Binding b = new Binding()
        def mock_job = [
                queue_id: queue_id,
                job_name:'jenkins_job_path',
                id: 12345,
                result: 'SUCCESS',
                url: 'http://fake'
        ]
        b.jenkins_core_api = [
                build:  { Map params -> return queue_id },
                list_builds: { Map params, Long start_time, Long end_time -> return [ mock_job ] }
        ]
        def jbo = get_module(b)
        jbo.init()
        def jobid = jbo.build(job_params)
        def job_stats = jbo.check_build_status()
        assert job_stats['completed'][job_name] == queue_id
        assert job_stats['newly_completed'][0] == job_name
        assert jbo.is_empty()
    }

    void test_check_build_status_failed_job_should_cancel_running_job() {
        def job_name = 'job1'
        def queue_id = 100
        def job_params = [name: job_name, job_name: 'jenkins_job_path']
        def job2_name = 'job2'
        def queue2_id = 101
        def job2_params = [name: job2_name, job_name: 'jenkins_job_path']
        Binding b = new Binding()
        def mock_job = [
                queue_id: queue_id,
                job_name:'jenkins_job_path',
                id: 12345,
                result: 'FAILURE',
                url: 'http://fake'
        ]
        def mock_job2 = [
                queue_id: queue2_id,
                job_name:'jenkins_job_path',
                id: 56789,
                result: null,
                url: 'http://fake'
        ]
        def queue_ids = [queue_id, queue2_id]
        b.jenkins_core_api = [
                build:  { Map params -> return queue_ids.pop() },
                list_builds: { Map params, Long start_time, Long end_time -> return [ mock_job, mock_job2 ] },
                stop_builds: { Map params, Long start_time, Long end_time -> return [ mock_job2 ] }
        ]
        def jbo = get_module(b)
        jbo.init([cancelOnError:true])
        def jobid = jbo.build(job_params)
        def job2id = jbo.build(job2_params)
        def job_stats = jbo.check_build_status()
        assert job_stats['failed'][job_name] == queue_id
        assert job_stats['newly_failed'][0] == job_name
        assert job_stats['failed'][job2_name] == queue2_id
        assert job_stats['newly_failed'][1] == job2_name
        assert job_stats['running'].size() == 0
    }

}