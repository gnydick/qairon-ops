# Jenkins Mac Builder Packer Recipe

## Packer build instructions

### Packer recipe environment variables
Environment variables:
* IAM_INSTANCE_PROFILE
* S3_BUCKET_NAME
* MAC_HOST_RESOURCE_GROUP_ARN
* MAC_LICENSE_CONFIGURATION_ARN

These environment variables should be set in a jenkins cloud packer node:
```
Manage Jenkins -> Manage Nodes And Clouds -> Configure Clouds -> "Pod Templates" Button  
-> Pod Template Details... (Packer Pod Template) -> Container Template (name: packer)  
-> Environment Variables
```

### Build Process
Allocate host:
> skip if MAC_HOST_RESOURCE_GROUP_ARN and MAC_LICENSE_CONFIGURATION_ARN provided
```shell
aws ec2 allocate-hosts --instance-type mac1.metal --auto-placement on --availability-zone ${AWS_REGION}a --quantity 1
```

Make:
```shell
make bbd_build_aws
```

Release host:
> skip if MAC_HOST_RESOURCE_GROUP_ARN and MAC_LICENSE_CONFIGURATION_ARN provided
```shell
aws ec2 release-hosts <host_id>
```

## Mac builder spin up instructions

### Pre-instantiate instructions
Create node in jenkins:
* remote root directory: c:\jenkins
* launch method: "Launch agent by connecting it to the master"
* custom wirkdir path: c:\jenkins\work
* keep in mind NODE_NAME, SECRET, and jnlpURL (https://jenkins.dev.qairon.com/computer/<node-name>/)

### Post-instantiate instructions
> !!! STUB, Not implemented
> Currently: 
> JENKINS_URL, JENKINS_NODE_NAME, JENKINS_SECRET_ID should be in EC2 User Data (json map object)
> Jenkins Agent Daemon will be started on boot
> Need to set jenkins password and to connect via VNC. 

Steps:
1. Connect using ssh
```shell
ssh -i <identity_file> ec2-user@<ec2_ip_address>
```
2. Change jenkins password
```shell
sudo passwd jenkins
```
3. Update /home/Users/jenkins/bin/agent.sh:
    * set JENKINS_URL value
    * set JENKINS_NODE_NAME value
    * put JENKINS_SECRET value into $JENKINS_BIN/.jenkins_secret

4. Start jenkins agent daemon (under ec2-user)
   ```
   sudo sudo launchctl unload /Library/LaunchDaemons/com.qairon.automation.jenkins.agent.plist
   sudo sudo launchctl load -w /Library/LaunchDaemons/com.qairon.automation.jenkins.agent.plist
   ```
5. Set
6. Login via VNC to start Jenkins User Graphical Session

## AWS Mac Builder Tips

### Additional Software:

Upload target binary to the s3 bucket (bucket name: ./aws/build.sh::S3_BUCKET_NAME)
```shell
aws s3 cp <binary_name> s3://$S3_BUCKET_NAME/macos/<binary_name> 
```

Add aws s3 download line into the ./aws/main.pkr.hcl (download binaries provisioner)
```shell
aws s3 cp s3://$S3_BUCKET_NAME/macos/<binary_name> <binary_name>
```

> Example:
> ```hcl
>  provisioner "shell" {
>     environment_vars = ["S3_BUCKET_NAME=${var.s3_bucket_name}"]
>     inline_shebang = "/bin/zsh -l"
>     inline = [
>         ...
>         "aws s3 cp s3://$S3_BUCKET_NAME/macos/<binary_name> <binary_name>"
>     ]
>  }
> ```

Add setup code (should be "silent" install):

   * AWS specific software: ./aws/scripts/setup.sh
   * common software: ./common/scripts/setup.sh

### Monkey patched

#### Disabled user password randomization
Config file:
```shell
/usr/local/aws/ec2-macos-init/init.toml
```

ManageEC2User module config (commented):
```toml
[[Module]]
Name = "ManageEC2User"
PriorityGroup = 2 # Second group
RunOnce = true # Run only on the first boot
FatalOnError = false # Must succeed  ########## <- changed to false
[Module.UserManagement]
   User = "ec2-user" # This user must exist locally in /Users/
   RandomizePassword = true # default is true
```
       


