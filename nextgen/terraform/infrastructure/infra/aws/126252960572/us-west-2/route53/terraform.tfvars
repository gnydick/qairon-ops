org             = "qairon"
dept            = "services"
environment     = "infra"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"


wi_vpc_ids = [
  "vpc-074b080f312234a06", # infra
  "vpc-0d3a9f8a8a2500f5f", # perf
  "vpc-0a46d80771eceec8d", # int
  "vpc-07d494c3c5bb9ce0b", # dev
  "vpc-08a9480ab9a90db12", # prod
  "vpc-0f4806d98b2185d4c", #legacy cicd,int-1
  "vpc-0bf00034b26b85348", #legacy winbuilder
  "vpc-0ed5fcb3adc05e2db", #legacy ego-ags-dev
  "vpc-0f10c447370df38fb", #legacy int-2
  "vpc-00236d9335eaaeceb", #legacy prod-1
  "vpc-0f0a9bea062d370ad" # prod imvu-data-eng
]

gmail_mx_records = [
  "1 ASPMX.L.GOOGLE.COM.",
  "5 ALT1.ASPMX.L.GOOGLE.COM.",
  "5 ALT2.ASPMX.L.GOOGLE.COM.",
  "10 ALT3.ASPMX.L.GOOGLE.COM.",
  "10 ALT4.ASPMX.L.GOOGLE.COM."
]


mx_records = {
}

public_zones = [
  "gen2.ops.tl"
]


gen2_subdomains = ["dev.di"]
gen2_orgs_ns = {
  imvu = {
    "dev.di" = {
      public = [
        "ns-1361.awsdns-42.org",
        "ns-1803.awsdns-33.co.uk",
        "ns-76.awsdns-09.com",
        "ns-919.awsdns-50.net"
      ]
      private = [
        "ns-0.awsdns-00.com.",
        "ns-1024.awsdns-00.org.",
        "ns-1536.awsdns-00.co.uk.",
        "ns-512.awsdns-00.net."
      ]
    }
  }
}
