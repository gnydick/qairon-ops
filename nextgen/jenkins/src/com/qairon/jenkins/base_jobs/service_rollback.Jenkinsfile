library("utility_lib@${scm.branches[0].name}")

properties([
    parameters([
        string(name: 'RELEASE_ID', description: 'qairon release id'),
    ])
])

node('helm-installer') {
    def spoke_profile, deployment_target_desc, helm_namespace, helm_release_name
    container('qcli') {
        def release_desc = readJSON text: (sh(script: "qcli release get ${params.RELEASE_ID}", returnStdout: true).trim())
        def deployment_desc = readJSON text: (sh(script: "qcli deployment get ${release_desc.deployment_id}", returnStdout: true).trim())
        def service_desc = readJSON text: (sh(script: "qcli service get ${deployment_desc.service_id}", returnStdout: true).trim())
        def deployment_target_bin_desc = readJSON text: (sh(script: "qcli deployment_target_bin get ${deployment_desc.deployment_target_bin_id}", returnStdout: true).trim())
        deployment_target_desc = readJSON text: (sh(script: "qcli deployment_target get ${deployment_target_bin_desc.deployment_target_id}", returnStdout: true).trim())
        def deployment_target_desc_defaults = readJSON text: deployment_target_desc.defaults
        spoke_profile = deployment_target_desc_defaults.spoke_profile
        def deployment_defaults = readJSON text: deployment_desc.defaults
        helm_namespace = utility.get_helm_namespace(service_desc, deployment_defaults)
        helm_release_name = utility.get_helm_release_name(service_desc, deployment_desc)
    }
    container('helm') {
        def cmd = $/
            export AWS_PROFILE=${spoke_profile}
            aws eks update-kubeconfig --name ${deployment_target_desc.name}
            helm history --max 10 -n ${helm_namespace} ${helm_release_name}
            helm rollback --wait -n ${helm_namespace} ${helm_release_name}
            helm status -n ${helm_namespace} ${helm_release_name}
            helm history --max 10 -n ${helm_namespace} ${helm_release_name}
        /$
        sh script:cmd
    }
}