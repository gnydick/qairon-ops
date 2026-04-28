Integration tests for gen2 jenkinsfiles.

The test/com/qairon/jenkins folder has unit tests that are runnable via gradle, without jenkins.

This folder has jenkinsfiles that need to be run on a jenkins node. We don't have a system for installing or maintaining these
jobs on dev or infra jenkins, they have to be managed manually.

TODO: create a framework so these tests can be installed and run on a jenkins box via gradle.
will need to have jenkins api key locally, specify the jenkins host, and a branch that has the code to be tested.
jobs should be in a folder on jenkins, maybe "integration-test" so they don't clutter the job namespace.
