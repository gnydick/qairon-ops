org = "qairon"
dept = "services"
environment = "dev"
role = "automation"
config = "default"
region = "us-west-2"
provider_region = "us-west-2"
tfstate_region = "us-west-2"

repos = [
  "alpine",
  "jenkins",
  "qairon",
  "ghost-proxy",
  "helm",
  "aws",
  "docker",
  "openjdk",
  "api-docs",
  "jenkins-qcli",
  "gamelift-pod",
  "packer",
  "external-dns",
  "atlantis",
  "ovpn",
  "datadog-cluster-agent",
  "datadog-agent",
  "tflt-check",
  "jdk11-builder",
  "ingress-nginx-controller",
  "ingress-nginx-kube-webhook-certgen",
  "ingress-nginx-defaultbackend-amd64",
  "mockserver",
  "web-runtime",
  "web-build",
  "p4client",
  "velero",
  "velero-plugin-for-aws",
  "jenkins-inbound-agent",
  "csi-secrets-store-linux-driver",
  "csi-secrets-store-linux-driver-crds",
  "csi-secrets-store-linux-driver-registrar",
  "csi-secrets-store-linux-livenessprobe"
]

repo_prefix= "arn:aws:ecr:us-west-2:702861675511:repository"
