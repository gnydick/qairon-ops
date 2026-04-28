library("utility_lib@${scm.branches[0].name}")

properties([
    parameters([
        string(name: 'LABEL', description: 'node labels, separated by spaces', trim: true),
        string(name: 'MAX_AGE', defaultValue: '300', description: 'if the build has been waiting longer than this many seconds, try to start a builder', trim: true),
        string(name: 'CLOUD_CLASS_NAME', defaultValue: 'com.amazon.jenkins.ec2fleet.EC2FleetCloud', description: 'class name of cloud', trim: true)
    ])
])

// get the list waiting builds with that label
@NonCPS
def need_builder(label, max_age, cloud_class) {
    def rtn = false
    def waiting_items = jenkins_core_api.get_queued_items(label)
    // if there are waiting builds, check to see if they require an ec2fleet node
    if (waiting_items.size()) {
        print("there are ${waiting_items.size()} waiting builds for label: ${label}")
        def eligible_computers = jenkins_core_api.find_computers(label)
        if (eligible_computers.size() == 0) {
            def cloud = jenkins_core_api.find_cloud(label)
            if (cloud && cloud.getClass().getName() == cloud_class) {
                print("found a cloud: ${cloud.name} but no builders for label ${label}")
                def waited = (System.currentTimeMillis() - waiting_items.first().getInQueueSince()) / 1000
                if (waited > Integer.parseInt(max_age)) {
                    print("item ${waiting_items.first()} waited for ${waited} seconds, taking action")
                    rtn = true
                }
            } else {
                print("no ${cloud_class} clouds exist for ${label}")
            }
        } else {
            // if there are any computers with this label, assume they will eventually free up
            print("there are ${eligible_computers.size()} suitable builders for the ${waiting_items.size()} waiting '${label}' build(s)")
        }
    }
    return rtn
}

def node_requests = [:]
params.LABEL.split().each { label ->
    if (need_builder(label, params.MAX_AGE, params.CLOUD_CLASS_NAME)) {
        node_requests[label] = {
            def request_start = System.currentTimeMillis()
            print("requesting node ${label}")
            node(label) {
                print("got node ${label} after ${(System.currentTimeMillis() - request_start)/1000} seconds")
            }
        }
    }
}

// launch node requests in parallel since each can take > 10 minutes
if (node_requests.size()) {
    parallel(node_requests)
}