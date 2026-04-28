locals {
  swarm_cidrs               = ["204.225.145.227/32"]
  bitbucket_pipelines_cidrs = [
    "34.199.54.113/32", # comment the identify of this IP
    "34.232.25.90/32", # comment the identify of this IP
    "34.232.119.183/32", # comment the identify of this IP
    "34.236.25.177/32", # comment the identify of this IP
    "35.171.175.212/32", # comment the identify of this IP
    "52.54.90.98/32", # comment the identify of this IP
    "52.202.195.162/32", # comment the identify of this IP
    "52.203.14.55/32", # comment the identify of this IP
    "52.204.96.37/32", # comment the identify of this IP
    "34.218.156.209/32", # comment the identify of this IP
    "34.218.168.212/32", # comment the identify of this IP
    "52.41.219.63/32", # comment the identify of this IP
    "35.155.178.254/32", # comment the identify of this IP
    "35.160.177.10/32", # comment the identify of this IP
    "34.216.18.129/32", # comment the identify of this IP
    "3.216.235.48/32", # comment the identify of this IP
    "34.231.96.243/32", # comment the identify of this IP
    "44.199.3.254/32", # comment the identify of this IP
    "174.129.205.191/32", # comment the identify of this IP
    "44.199.127.226/32", # comment the identify of this IP
    "44.199.45.64/32", # comment the identify of this IP
    "3.221.151.112/32", # comment the identify of this IP
    "52.205.184.192/32", # comment the identify of this IP
    "52.72.137.240/32" # comment the identify of this IP
  ]
  bitbucket_webhook_cidrs = [
    "13.52.5.96/28",
    "13.236.8.224/28",
    "18.136.214.96/28",
    "18.184.99.224/28",
    "18.234.32.224/28",
    "18.246.31.224/28",
    "52.215.192.224/28",
    "104.192.137.240/28",
    "104.192.138.240/28",
    "104.192.140.240/28",
    "104.192.142.240/28",
    "104.192.143.240/28",
    "185.166.143.240/28",
    "185.166.142.240/28"
  ]
  additional_addresses = [
    "204.225.145.227/32" #address for triggering swarm-test
  ]
}


