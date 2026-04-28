## Information

This folder has a configurations for Karpenter node autoscaler. Currently we have a following list of Node Tiers:
1. tier=services -  a general one, for services and other tools
2. tier=streaming - only for spark-streaming pods, will use affinity + tolerations
