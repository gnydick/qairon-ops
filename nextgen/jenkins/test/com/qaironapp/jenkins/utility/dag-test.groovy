import org.junit.Test.*
import groovy.json.JsonSlurper
import groovy.test.GroovyTestCase

class DagTests extends GroovyTestCase {
    Object get_engine() {
        def module_path = "../src/com/qairon/jenkins/utility/dag.groovy"
        // add bindings to mock Jenkins functions
        Binding b = new Binding()
        b.env = [JOB_ID:'000']
        b.string = { params -> return params }
        b.node = { String name, Closure c -> c() }
        b.container = { String name, Closure c -> c() }
        b.stage = { String name, Closure c -> c() }
        b.dir = { String name, Closure c -> c() }
        b.build = { params -> println("build ${params.name}") }
        b.readJSON = { Map params ->
            println("readJSON ${params.file}")
            return [ targets: [ target_2: "a-different-target" ] ]
        }
        b.readYaml = { Map params -> println("readYaml ${params.file}") }
        b.utility = [
                get_qairon_build: { String service, String repo_type, String release_branch ->
                    return "${service}-${release_branch}-build-123" },
                get_qairon_build_record: { String service, String repo_type, String release_branch ->
                    return [id:"${service}-${release_branch}-build-123"] },
                get_qairon_release: { String build_id, String deployment_id ->
                    return "${build_id}-release-123" },
                get_qairon_release_record: { String build_id, String deployment_id ->
                    return [id:"${build_id}-${deployment_id}-123"] }
        ]
        b.currentBuild = [
                durationString: "60"
        ]
        // stub the library include
        b.scm = [ branches: [ [ name: "some-branch-name"] ] ]
        b.library = {}
        def script = new GroovyShell(b).parse( new File( module_path ) )
        return script.run()
    }

    void test_init_context() {
        // def init_context(configs, release_branch, build_params) {
        def engine = this.get_engine()
        def context = engine.init_context([], "a-fake-release-branch", [])
        assert context['REPO_TYPE'] == 'p4'
        assert context['RELEASE_BRANCH'] == 'a-fake-release-branch'

        def config_map = [
            dev:
               [ target1: [ build_args:"dev job1 args" ],
                 target2: [ build_args:"dev job2 args" ],
                 target3: [ build_args:"dev job3 args" ] ],
            test:
                [ target1: [ build_args:"test job1 args" ],
                  target2: [ build_args:"test job2 args" ],
                  target3: [ build_args:"test job3 args" ] ]
        ]
        def build_params_map = [
            configuration:"test",
            context: [ target2: [ build_args:"totally different value" ] ]
        ]
        context = engine.init_context(config_map, "some-branch", build_params_map)
        assert context.target1.build_args == config_map.test.target1.build_args
        assert context.target2.build_args == build_params_map.context.target2.build_args
        assert context.target3.build_args == config_map.test.target3.build_args
    }

    void test_parse_dag() {
        def dag = [
                "windows-editor": [ type: "build", service: "qaironapp:astral:windows-editor" ]
        ]
        def graph = this.get_engine().parse_dag(dag)
        assert graph.size() == 1
    }

    void test_get_context_var() {
        def mock_build_id = "MOCK_BUILD"
        def context = [
                outputs: [ "qaironapp:astral:windows-editor": [ build_id: mock_build_id ] ]
        ]
        def var = this.get_engine().get_context_var(context, '$context.services.qaironapp:astral:windows-editor.build_id')
        assert var == mock_build_id
    }

    void test_get_generic_job_parameters() {
        def generic_job_params = [ BUILD_ID: '$context.services.qaironapp:astral:windows-editor.build_id' ]
        def mock_build_id = "MOCK_BUILD_123"
        def node_name = "generic-job"
        def dag = [
                "generic-job": [ type: "jenkins", jenkins_job: "CICD/a-fake-job", job_parameters: generic_job_params ]
        ]
        def context = [
                outputs: [ "qaironapp:astral:windows-editor": [ build_id: mock_build_id ]]
        ]
        def engine = this.get_engine()
        def graph = engine.parse_dag(dag)
        def params = engine.get_generic_job_params(graph[node_name], context)
        assert params["BUILD_ID"] == mock_build_id
    }

    void test_get_jenkins_job_with_generic_job() {
        def generic_job_params = [ BUILD_ID: '$context.services.qaironapp:astral:windows-editor.build_id' ]
        def node_name = "generic-job"
        def jenkins_job_name = "CICD/a-fake-job"
        def dag = [
                "generic-job": [ type: "jenkins", jenkins_job: jenkins_job_name, job_parameters: generic_job_params ]
        ]
        def mock_build_id = "MOCK_BUILD_456"
        def context = [
                outputs: [ "qaironapp:astral:windows-editor": [ build_id: mock_build_id ]]
        ]
        def engine = this.get_engine()
        def graph = engine.parse_dag(dag)
        def job = engine.get_jenkins_job(graph, node_name, context)
        assert job.name == jenkins_job_name
        assert job.parameters["BUILD_ID"] == mock_build_id
    }

    void test_get_jenkins_job_with_custom_universal() {
        def node_name = "some-node-1"
        def mock_jenkins_job_name = "CICD/a-fake-job"
        def dag = [
                "some-node-1": [ type: "build" ],
                "some-node-2": [ type: "build" ]
        ]
        def context = [
                "universal-jobs": [ "build": mock_jenkins_job_name ]
        ]
        def engine = this.get_engine()
        def graph = engine.parse_dag(dag)
        def job = engine.get_jenkins_job(graph, node_name, context)
        assert job.name == mock_jenkins_job_name
    }

    void test_apply_context_dev0_dag() {
        def dag_path = "resources/com/qairon/jenkins/engines/builder/dag/dev0-dag.json"
        def node_to_configure = 'bake-ios-client'
        def value_from_context = 'abcdef'
        def jsonSlurper = new JsonSlurper()
        def dag = jsonSlurper.parse(new File(dag_path))
        def engine = this.get_engine()
        def graph = engine.parse_dag(dag.targets)
        // check the value before merging context
        assert graph[node_to_configure].deployment == 'dev:apple:appstore:us:default:ios:testflight:qaironapp:astral:ios-client:default'
        def context = [RELEASE_BRANCH:'DL', 'bake-ios-client': ['deployment':value_from_context]]
        graph = engine.apply_context(graph, context)
        // check the value after merging context
        assert graph[node_to_configure].deployment == value_from_context
    }

    void test_apply_context_from_file_dag() {
        def dag_path = "resources/com/qairon/jenkins/engines/builder/dag/copy-values-from-config-dag.json"
        def build_node = 'fake-build-target'
        def bake_node = 'fake-bake-target'
        def deploy_node = 'fake-deploy-target'
        def build_args_value_from_config = 'some-build-args'
        def deployment_value_from_config = 'some-deploy-id'
        def jsonSlurper = new JsonSlurper()
        def dag = jsonSlurper.parse(new File(dag_path))
        def engine = this.get_engine()
        def graph = engine.parse_dag(dag.targets)
        // check the value before merging context
        assert !graph[build_node].build_args
        assert !graph[bake_node].deployment
        assert !graph[deploy_node].deployment
        graph = engine.apply_context(graph, dag.configurations.dev)
        // check the value after merging context
        assert graph[build_node].build_args == build_args_value_from_config
        assert graph[bake_node].deployment == deployment_value_from_config
        assert graph[deploy_node].deployment == deployment_value_from_config
    }

    void test_validate_dev0_dag() {
        def dag_path = "resources/com/qairon/jenkins/engines/builder/dag/dev0-dag.json"
        def jsonSlurper = new JsonSlurper()
        def dag = jsonSlurper.parse(new File(dag_path))
        def engine = this.get_engine()
        def graph = engine.parse_dag(dag.targets)
        graph = engine.apply_context(graph, [])
        engine.validate(graph)

        // should throw an error
        dag_path = "resources/com/qairon/jenkins/engines/builder/dag/missing-deployment-dag.json"
        dag = jsonSlurper.parse(new File(dag_path))
        graph = engine.parse_dag(dag.targets)
        def threw_validation_error = false
        try {
            engine.validate(graph)
        } catch (AssertionError e) {
            threw_validation_error = true
        }
        assert threw_validation_error

        // should throw an error
        dag_path = "resources/com/qairon/jenkins/engines/builder/dag/bad-context-dag.json"
        dag = jsonSlurper.parse(new File(dag_path))
        graph = engine.parse_dag(dag.targets)
        threw_validation_error = false
        try {
            engine.validate(graph)
        } catch (AssertionError e) {
            assert e.message.startsWith("invalid context variable index: wrong-service-name")
            threw_validation_error = true
        }
        assert threw_validation_error
    }

    void test_sync_context_dev0_dag() {
        def dag_path = "resources/com/qairon/jenkins/engines/builder/dag/dev0-dag.json"
        def jsonSlurper = new JsonSlurper()
        def dag = jsonSlurper.parse(new File(dag_path))
        def engine = this.get_engine()
        def graph = engine.parse_dag(dag.targets)
        def context = [RELEASE_BRANCH:'DL', 'windows-client':['skip':false]]
        graph = engine.apply_context(graph, context)
        engine.sync_context(graph, context)
        // some random spot checks.
        // TODO: pass fixture data to get_engine(). build-123 is always returned in the mocks set up by get_engine()
        assert context.outputs['qaironapp:astral:ios-client'].build_id == 'qaironapp:astral:ios-client-DL-build-123'
        assert graph['ios-client'].containsKey('skip')
        assert graph['ios-client'].skip
        assert graph['windows-client'].containsKey('skip')
        assert !graph['windows-client'].skip
        assert !graph['gamelift-fleet-completion'].containsKey('skip')
    }

    void test_update_context_dev0_dag() {
        def dag_path = "resources/com/qairon/jenkins/engines/builder/dag/dev0-dag.json"
        def jsonSlurper = new JsonSlurper()
        def dag = jsonSlurper.parse(new File(dag_path))
        def engine = this.get_engine()
        def graph = engine.parse_dag(dag.targets)
        def context = [RELEASE_BRANCH:'DL']
        engine.update_context(graph, 'ios-client', context)
        // some random spot checks
        assert context.outputs['qaironapp:astral:ios-client'].build_id == 'qaironapp:astral:ios-client-DL-build-123'
    }

    void test_execute_simple_dag() {
        def dag_path = "resources/com/qairon/jenkins/engines/builder/dag/simple-dag.json"
        def jsonSlurper = new JsonSlurper()
        def dag = jsonSlurper.parse(new File(dag_path))
        def engine = this.get_engine()
        def graph = engine.parse_dag(dag.targets)
        print("test graph: ${graph}")
        def context = [RELEASE_BRANCH:'DL', TIMEOUT:60]
        def jenkins = [
                build: { return 1; },
                check_build_status: { return [newly_completed:['fake-target'], newly_failed:[]] },
                is_empty: { return false; }
        ]
        engine.execute(graph, context, jenkins)
        // all nodes should be removed
        assert graph.size() == 0
        // context will have a build in it
        assert context.outputs['fake-service'].build_id == 'fake-service-DL-build-123'
    }

    void test_prune() {
        def dag_path = "resources/com/qairon/jenkins/engines/builder/dag/multiple-products-dag.json"
        def jsonSlurper = new JsonSlurper()
        def dag = jsonSlurper.parse(new File(dag_path))
        def engine = this.get_engine()
        def graph = engine.parse_dag(dag.targets)
        graph = engine.prune(graph, 'wait-for-server')
        assert graph.size() == 7
    }

    void test_add_node() {
        def engine = this.get_engine()
        def graph = [:]
        engine.add_node(graph, 'node-a', [name: 'node-a', type:'build', service:'fake-service'])
        engine.add_node(graph, 'node-b', [name: 'node-b', type:'build', foo:'bar'])
        engine.add_node(graph, 'node-c', [name: 'node-c', type:'build', build_args:'node-c-build-args'])
        engine.add_node(graph, 'node-d', [name: 'node-d', type:'bake', build_args:'node-d-bake-args', depends:['node-a']])
        engine.add_node(graph, 'node-e', [name: 'node-d', type:'jenkins_job', skip:true])
        assert !graph['node-b'].containsKey('foo')
        assert graph['node-c'].build_args == 'node-c-build-args'
        assert !graph['node-d'].containsKey('build_args')
        assert graph['node-d'].service == 'fake-service'
        assert graph['node-e'].skip
    }

    void test_set_skip_from_context() {
        def engine = this.get_engine()
        def graph = [:]
        engine.add_node(graph, 'do_skip', [name: 'do_skip', type:'build' ])
        engine.add_node(graph, 'default_skip', [name: 'default_skip', type:'build' ])
        engine.add_node(graph, 'dont_skip', [name: 'dont_skip', type:'build' ])
        graph = engine.apply_context(graph, [do_skip:[skip:true], dont_skip:[skip:false]])
        assert graph.size() == 3
        assert graph['do_skip'].skip
        assert !graph['dont_skip'].skip
        assert !graph['default_skip'].containsKey('skip')
    }

    void test_text_interpolate() {
        def engine = this.get_engine()
        def message = 'val1: ${context.var1} val2: ${context.var2} env: ${env.JOB_ID}'
        def interp_message = engine.interpolate(message, [var1:"abc", var2:"123"])
        assert interp_message == 'val1: abc val2: 123 env: 000'
    }

    void test_get_notification() {
        def engine = this.get_engine()
        def doc = [
            notify: [
                success:[channel:'$context.variables.SUCCESS_CHANNEL', message:'$context.variables.SUCCESS_MESSAGE'],
                failure:[channel:'$context.variables.FAILURE_CHANNEL', message:'$context.variables.FAILURE_MESSAGE']],
                ]
        def ctx = [
            variables: [
                SUCCESS_MESSAGE:"yay",
                SUCCESS_CHANNEL:"#yay",
                FAILURE_MESSAGE:"boo",
                FAILURE_CHANNEL:"#boo"]
                ]
        engine._document = doc
        engine._context = ctx
        def notification = engine.get_notification('success')
        assert notification.channel == "#yay"
        assert notification.message == "yay"
        notification = engine.get_notification('failure')
        assert notification.channel == "#boo"
        assert notification.message == "boo"
    }

    void test_apply_context_generic_job() {
        def dag_path = "resources/com/qairon/jenkins/engines/builder/dag/apply-context-jenkins-job-dag.json"
        def node_to_configure = 'a-jenkins-job'
        def default_value = 'some-default-value'
        def new_value = 'some-new-value'
        def jsonSlurper = new JsonSlurper()
        def dag = jsonSlurper.parse(new File(dag_path))
        def engine = this.get_engine()
        def graph = engine.parse_dag(dag.targets)
        // check the value before merging context
        assert graph[node_to_configure].job_parameters.GAMELIFT_RELEASE_ID == default_value
        def context = [RELEASE_BRANCH:'DL',
                       'a-jenkins-job': ['job_parameters': ['GAMELIFT_RELEASE_ID': new_value ] ] ]
        graph = engine.apply_context(graph, context)
        // check the value after merging context
        assert graph[node_to_configure].job_parameters.GAMELIFT_RELEASE_ID == new_value
    }

    void test_merge_maps() {
        def engine = this.get_engine()
        def lhs = [ lhs_a: "a", lhs_b: "b", both_same:"same", both_diff:"lhs",
                    level1: [level2:"lhs-level2" ],
                    lhs_level1: [data1:"1", data2:"2", level2:[more_data:"here"]]]
        def rhs = [ rhs_a: "c", both_same:"same", both_diff:"rhs", level1: [level2:"rhs-level2" ]]
        def merged = engine.merge_maps(lhs, rhs)
        assert merged.both_same == lhs.both_same
        assert merged.both_same == rhs.both_same
        assert merged.both_diff == rhs.both_diff
        assert merged.level1.level2 == rhs.level1.level2
        assert merged.lhs_level1.data1 == lhs.lhs_level1.data1
        assert merged.lhs_level1.level2.more_data == lhs.lhs_level1.level2.more_data
    }
}