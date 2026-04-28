# Shared Infra for EMR

## S3
### buckets for common uses

These buckets will all have multi-tenant security patterns

* logs: all emr clusters will log to this bucket
* runtime
* data

### Security Policy
We use OwnerEnforced/No ACL security. Bucket permissions are by default Deny and access to these objects are filtered
based on tags on the principal 

## KMS
There is a default kms key used to encrypt all of the buckets' data

## RDS config
### `accessor_subnets_cidrs`
These are the subnets that are allowed to connect to the rds cluster
### `subnet_ids`
These are the subnets that rds will use

## Security Groups
### `additional_slave_sg_id`

### `additional_master_sg_id`
