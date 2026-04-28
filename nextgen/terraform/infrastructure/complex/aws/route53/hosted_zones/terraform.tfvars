region          = "us-west-2"
provider_region = "us-west-2"
environment     = "infra"
tier            = "public"
config          = "default"
role            = "dns"
dept            = "services"
org             = "qairon"
zones           = {
  "qairon.com" : {
    "Tier" : "Public"
  }
}





cname-records = {
  "qairon.com" = {

    "_69165991029dfffc127346ebfc7fe5f4.foo.qairon.com." : "_4d540f24e8559c33c926101b260778e2.gwpjclltnz.acm-validations.aws.",
    "corp.qairon.com." : "onelogin.qairon.com."
  }
}

subdomains = {
  "qairon.com" = {

  }

  "qairon.de" = {}

}
qairon-com-delegated_subdomains = {
}
