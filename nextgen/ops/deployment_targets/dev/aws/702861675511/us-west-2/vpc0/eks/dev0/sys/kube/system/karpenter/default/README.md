## Information

This folder has a configurations for Karpenter node autoscaler. Currently we have a following list of Node Tiers:
1. tier=services -  a general one, for qairon-services and other tools
2. tier=jenkins-workload - only for jenkins pods, will use affinity + tolerations
4. tier=big-iron - for big deployments, like jenkins controller