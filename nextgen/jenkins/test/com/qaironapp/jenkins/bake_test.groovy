import org.junit.Test.*
import groovy.json.JsonSlurper
import groovy.test.GroovyTestCase

class UniversalBakeTest extends GroovyTestCase {
    Script get_baker() {
        def module_path = "../src/com/qairon/jenkins/bake.jenkinsfile"
        def baker = new GroovyShell().parse(new File(module_path))
        return baker
    }

    void test_load_baker() {
        def baker = this.get_baker()
        assert baker
    }
}