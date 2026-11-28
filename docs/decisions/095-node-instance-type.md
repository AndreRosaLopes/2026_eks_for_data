# D-095 — Node Instance Type for the Platform

Status: Accepted
Date: 2026-11-28
Phase: specs/06-workload-resource-sizing

## Context

The measured requests total about 1.5 vCPU and 7 GiB
([06.03 results](../../specs/06-workload-resource-sizing/03-measure/spec.md#results)). The database
volumes sit in two zones (four in us-east-1b, Airbyte's in us-east-1a), so at least two nodes are
needed. Of the combinations the built-in `general-purpose` NodePool (Auto Mode's node rule: families
c, m and r, on-demand, amd64) can produce, 2× m6a.large is the cheapest that leaves room for jobs
(US$ 0.173/h of EC2). Auto Mode does not let you change the built-in NodePools, only enable or
disable them; AWS advises adding custom NodePools alongside them. When several NodePools match a
pod, Karpenter (the Auto Mode node provisioner) uses the one with the highest `weight`; without
weights, it picks one at random.

## Alternatives

| Alternative | Best Practices | Simplicity | Cost | Consistency with the Whole |
|---|---|---|---|---|
| A. Custom NodePool for `m6a.large`, `weight` 100; `general-purpose` kept as a fallback | Best practice: AWS says to add custom NodePools alongside the defaults and to weight overlapping NodePools | One NodePool; if m6a.large is unavailable, pods fall back to `general-purpose` | ~US$ 0.173/h of EC2 for two nodes | Meets D-006 (Auto Mode) and D-075 (built-in pools not modified) |
| B. Custom NodePool for `m6a.large`; `general-purpose` disabled | Accepted practice: AWS allows disabling the built-in pools once custom ones exist | One NodePool, a custom NodeClass (the default one is not created without built-in pools) and a compute config change; pods stay Pending if m6a.large is unavailable | Same | Meets D-006; drops the `general-purpose` pool D-006 chose |
| C. `general-purpose` only (today) | Accepted practice: the AWS default | No new object; Karpenter chooses c, m or r | Varies; ~US$ 0.230/h with today's 3× c6a.large | Meets D-006 and D-075 |

## Decision

- **Recommended:** A, because it is the AWS best practice (custom NodePool alongside the default,
  weighted) and keeps a fallback when m6a.large capacity runs short.
- **Chosen:** A
- **Reason:** follows the recommendation, after the user asked for the m6a.large family. A node
  created by the fallback is not necessarily replaced by an m6a.large later (consolidation weighs
  price and usage, not weight; inferred from the Karpenter docs, not verified).

## Sources

- [Amazon EKS: create a node pool for EKS Auto Mode](https://docs.aws.amazon.com/eks/latest/userguide/create-node-pool.html)
- [EKS Best Practices: Karpenter (mutually exclusive or weighted NodePools)](https://docs.aws.amazon.com/eks/latest/best-practices/karpenter.html)
- [Karpenter: NodePools (weight)](https://karpenter.sh/docs/concepts/nodepools/)
- [Amazon EKS: cost optimization in EKS Auto Mode](https://docs.aws.amazon.com/eks/latest/userguide/auto-cost-control.html)
- AWS Pricing API (us-east-1, on-demand Linux, 2026-11-28): m6a.large US$ 0.0864/h, c6a.large
  US$ 0.0765/h, r6a.large US$ 0.1134/h
- Cluster on 2026-11-28: `kubectl get nodepool general-purpose` (requirements), `kubectl get pv`
  (volume zones)
