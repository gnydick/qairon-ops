module "external-dns" {
  source = "../../../../../../templates/modules/aws/sa-iam-role"
  cluster_oidc_provider = "oidc.eks.us-west-2.amazonaws.com/id/000969FCB4745752A468FDC9055837E5"
  cluster_oidc_provider_arn = "arn:aws:iam::407733091588:oidc-provider/oidc.eks.us-west-2.amazonaws.com/id/000969FCB4745752A468FDC9055837E5"
  role_name = "ExternalDns"
  sa = "system:serviceaccount:default:external-dns"
}

resource "aws_iam_policy" "external-dns-policy" {
  name = "ExternalDnsPolicy"
  policy =<<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "route53:ChangeResourceRecordSets"
      ],
      "Resource": [
        "arn:aws:route53:::hostedzone/*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "route53:ListHostedZones",
        "route53:ListResourceRecordSets"
      ],
      "Resource": [
        "*"
      ]
    }
  ]
}

EOF
}

resource "aws_iam_role_policy_attachment" "external-dns" {

  policy_arn = aws_iam_policy.external-dns-policy.arn
  role = module.external-dns.role_name
}