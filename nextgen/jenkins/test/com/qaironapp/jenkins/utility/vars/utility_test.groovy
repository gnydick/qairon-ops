import org.junit.Test.*
import groovy.json.JsonSlurper
import groovy.test.GroovyTestCase

class UtilityTest extends GroovyTestCase {
    Script get_util() {
        def module_path = "../src/com/qairon/jenkins/utility/vars/utility.groovy"
        def util = new GroovyShell().parse(new File(module_path))
        return util
    }

    void test_is_tainted_build() {
        def util = this.get_util()
        assert !util.is_tainted_build("DL@123", "p4")
        assert !util.is_tainted_build("12@123", "p4")
        assert util.is_tainted_build("12@DL", "p4")
        assert util.is_tainted_build("DL@1234+567", "p4")

        assert !util.is_tainted_build("tags/a-tag", "git")
        assert util.is_tainted_build("tag/a-tag", "git")
        assert util.is_tainted_build("branch/a-branch", "git")
    }

    void test_is_blessed_environment() {
        def util = this.get_util()
        assert util.is_blessed_environment('prod')
        assert util.is_blessed_environment('legacy')
        assert !util.is_blessed_environment('dev')
    }

    void test_upload_make_engine_artifacts() {
        def util = this.get_util()
        def uploads = util.upload_make_engine_artifacts('build', "", null, 1, [])
        assert uploads.size() == 0
    }
}