#!/bin/bash

# userdata for EKS worker nodes to properly configure Kubernetes applications on EC2 instances
# https://docs.aws.amazon.com/eks/latest/userguide/launch-workers.html
# https://aws.amazon.com/blogs/opensource/improvements-eks-worker-node-provisioning/
# https://github.com/awslabs/amazon-eks-ami/blob/master/files/bootstrap.sh#L97

#!/bin/bash
set -o xtrace
/etc/eks/bootstrap.sh ${CLUSTER_NAME} --b64-cluster-ca '${CLUSTER_DATA_AUTH}' --apiserver-endpoint '${CLUSTER_ENDPOINT}' --kubelet-extra-args '${KUBE_EXTRA_ARGS}'
/opt/aws/bin/cfn-signal --exit-code $$? \
         --stack  ${STACK_NAME} \
         --resource NodeGroup  \
         --region ${AWS_REGION}
