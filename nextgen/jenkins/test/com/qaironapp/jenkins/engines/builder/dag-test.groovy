import org.junit.Test.*
import groovy.json.JsonSlurper
import groovy.test.GroovyTestCase

class DagBuildEngineTests extends GroovyTestCase {
    Script get_engine() {
        def module_path = "../src/com/qairon/jenkins/engines/builder/dag.Jenkinsfile"
        // add bindings to mock Jenkins functions
        Binding b = new Binding()
        b.env = [JOB_ID: '000']
        b.string = { params -> return params }
        b.node = { String name, Closure c -> c() }
        b.container = { String name, Closure c -> c() }
        b.stage = { String name, Closure c -> c() }
        b.dir = { String name, Closure c -> c() }
        b.build = { params -> println("build ${params.name}") }
        b.readJSON = { Map params ->
            println("readJSON ${params.file}")
            return [targets: [target_2: "a-different-target"]]
        }
        b.readYaml = { Map params -> println("readYaml ${params.file}") }
        b.parallel = { map ->
            map.each { k, v ->
                if (k != "failFast") {
                    println("call ${k}")
                    return v()
                }
            }
        }
        b.utility = [
                get_qairon_build       : { String service, String repo_type, String release_branch ->
                    return "${service}-${release_branch}-build-123"
                },
                get_qairon_build_record: { String service, String repo_type, String release_branch ->
                    return [id: "${service}-${release_branch}-build-123"]
                },
                get_qairon_release     : { String build_id, String deployment_id -> return "${build_id}-release-123" }
        ]
        b.currentBuild = [
                durationString: "60"
        ]
        // TODO we can use a singleton, since the class doesn't store any instance variables
        def engine = new GroovyShell(b).parse(new File(module_path))
        return engine
    }

    void test_load_dag_from_repo() {
        def repo_module = new Expando()
        repo_module.pull = {
            repo, branch ->
                "print pull ${branch}"
                return [root_dir: '.']
        }
        def service_defaults =
                [build: [engine_parameters: [dag: "build/orchestrations/astral-build-dev0.json", jenkins_node:"default"]]]
        def engine = this.get_engine()
        def dag = engine.load_dag_from_repo([], repo_module, "SOME-STREAM", service_defaults)
        // dag is defined in the mock readJSON in get_engine()
        assert dag.targets.target_2 == "a-different-target"
    }
}