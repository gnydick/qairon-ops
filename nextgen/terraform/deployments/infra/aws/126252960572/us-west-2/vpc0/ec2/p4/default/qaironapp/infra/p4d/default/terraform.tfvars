# ssh username = rocky

org             = "qairon"
dept            = "services"
environment     = "infra"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"
azs             = [
  "us-west-2a",
  "us-west-2b",
  "us-west-2c",
  "us-west-2d"
]


name                   = "infra-p4"
case_sensitivity       = "sensitive"
swarm_root_volume_size = 32

swarm_instance_type  = "r5.4xlarge"
p4d_instance_type    = "c5.4xlarge"
notification_email   = "qairon-services-infra@ops.tl"
key_pair_name        = "infra-vpc0-p4d"
enable_swarm         = "true"
enable_backups       = "true"
depot_volume_size    = 1024
metadata_volume_size = 4096
log_volume_size      = 256

volumes = {
  helix : {
    depot : {
      volume_size : 1024
      throughput : 500
      iops : 6000
      volume_type : "gp3"
      encrypted : true
      device_name : "/dev/sdf"
    }
    metadata : {
      volume_size : 4096
      throughput : 500
      iops : 6000
      volume_type : "gp3"
      encrypted : true
      device_name : "/dev/sdh"
    }
    log : {
      volume_size : 256
      throughput : 500
      iops : 6000
      volume_type : "gp3"
      encrypted : true
      device_name : "/dev/sdg"
    }
  }
  swarm : {}
}

access_cidrs = ["108.86.9.164/32", "35.83.38.119/32", "54.201.248.135/32", "54.184.23.84/32", "44.232.242.133/32", "76.126.164.87/32", "204.225.145.227/32"]
ssh_access_cidrs = ["108.86.9.164/32", "35.83.38.119/32", "54.201.248.135/32", "54.184.23.84/32", "44.232.242.133/32", "76.126.164.87/32", "204.225.145.227/32"]
# tom, 4 x vpn nat_gw, gnydick, corp p4



