resource "aws_route53_traffic_policy" "vpn-traffic-policy" {
  name     = "vpn-gateway-gen2-ga"
  document = <<EOF
{
  "AWSPolicyFormatVersion": "2015-10-01",
  "RecordType": "CNAME",
  "Endpoints": {
    "endpoint-geo-MzVF": {
      "Type": "value",
      "Value": "a777465f864eb4acdb94f9857cb234ff-7b1b723e3cdaded9.elb.us-west-2.amazonaws.com"
    },
    "endpoint-geo-sBWs": {
      "Type": "value",
      "Value": "ad8ab7da1fdff57f8.awsglobalaccelerator.com"
    }
  },
  "Rules": {
    "geo-start-KHoL": {
      "RuleType": "geo",
      "Locations": [
        {
          "EndpointReference": "endpoint-geo-MzVF",
          "IsDefault": false,
          "Country": "CA",
          "EvaluateTargetHealth": true
        },
        {
          "IsDefault": false,
          "Country": "US",
          "EvaluateTargetHealth": true,
          "EndpointReference": "endpoint-geo-MzVF"
        },
        {
          "EndpointReference": "endpoint-geo-sBWs",
          "IsDefault": true,
          "Country": "*",
          "EvaluateTargetHealth": true
        }
      ]
    }
  },
  "StartRule": "geo-start-KHoL"
}
EOF
}

resource "aws_route53_traffic_policy_instance" "vpn-traffic-policy-instance" {
  name                   = "vpn-gateway.gen2.ops.tl"
  traffic_policy_id      = aws_route53_traffic_policy.vpn-traffic-policy.id
  traffic_policy_version = 1
  hosted_zone_id         = module.public_zones["gen2.ops.tl"].hosted_zone_id
  ttl                    = 360
}
