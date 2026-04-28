# Jenkins Windows Builder Packer Recipe  

## Packer build instructions

### Recipe params
Environment variables:
* IAM_INSTANCE_PROFILE
* S3_BUCKET_NAME

Packer variables:
 * aws_instance_type (ec2 instance type)
 * install_amd_gpu_driver (bool)



These environment variables should be set in a jenkins cloud packer node:
```
Manage Jenkins -> Manage Nodes And Clouds -> Configure Clouds -> "Pod Templates" Button  
-> Pod Template Details... (Packer Pod Template) -> Container Template (name: packer)  
-> Environment Variables
```

## Windows builder spin up instruction

### Pre-instantiate instructions
Create node in jenkins: 
 * remote root directory: c:\jenkins
 * launch method: "Launch agent by connecting it to the master"
 * custom wirkdir path: c:\jenkins\work
 * keep in mind NODE_NAME, SECRET, and jnlpURL (https://jenkins.dev.qairon.com/computer/<node-name>/)


### Post-instantiate instructions
Steps: 
1. Login to builder (RDP)
2. Set jenkins user password
   ```
   $jenkinsUserPassword = ConvertTo-SecureString '<JENKINS_USER_PASSWORD>' -AsPlainText -Force
   $jenkinsUser = Set-LocalUser -Name "jenkins" -Password $jenkinsUserPassword
   ```
3. Update c:\jenkins\jenkins-agent.xml:
   * replace JENKINS_SECRET with node secret
   * JENKINS_NODE_NAME with node name
   * JENKINS_PASSWORD with jenkins user password
   * validate jnlpUrl (proto, host, port) in the arguments
   * validate jnlpUrl (proto, host, port) in the download sections
4. Setup and start jenkins service
   ```
   cd c:\jenkins
   jenkins-agent.exe install
   jenkins-agent.exe start
   ```

### Troubleshooting

#### Coordinator version mismatch

Message (appears during the build process)
```
Coordinator version mismatch:
This Agent's version is different than the Coordinator's version.
All builds will run in standalone mode.
```

How to fix
Update builder's agent:
 * connect to builder
 * agent icon right click -> update

#### Cannot update version of an unsubscribed agent
TODO: update message
Message (appears during the update)
```
cannot update version of an unsubscribed agent
```

Subscribe and update incredibuild agent:
   * connect to Coordinator ec2 instance
   * find new created agent
   * right-click -> Subscribe
   * right-click -> Update


