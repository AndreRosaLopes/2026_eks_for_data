# D-092 — Resource Sizing Rule

Status: Accepted
Date: 2026-11-28
Phase: specs/06-workload-resource-sizing

## Context

[D-018](018-workload-resource-requests.md) chose to measure usage first and then set requests (CPU
request only; memory request equal to the memory limit), to be revisited "earlier if pods are
evicted or OOM-killed". On 2026-11-28 a `c6a.large` node stopped responding during a bring-up while
running 25 pods, 19 of them with no requests (BestEffort); its pods were evicted. With usage now
measured ([D-091](091-resource-usage-measurement.md)), a rule is needed to turn the measurements into
values. EKS best practices say not to set CPU limits (with no limit, the CPU request works as a
weight and a container can use idle CPU) and to set the memory limit equal to the memory request,
because Karpenter ignores limits when scheduling and consolidating. AWS Prescriptive Guidance gives
"p95 + 20%" as a rule of thumb.

## Alternatives

| Alternative | Best Practices | Simplicity | Cost | Consistency with the Whole |
|---|---|---|---|---|
| A. CPU request = p95 + 20%, no CPU limit; memory request = memory limit = peak + 20% | Follows EKS guidance (no CPU limit, memory limit = request) and the AWS p95 + 20% rule | One rule for every container | Close to real usage | Keeps D-018's direction; the same rule applies on AKS and GKE |
| B. CPU and memory = observed peak; CPU limit = request | A CPU limit throttles JVM startups even on an idle node (the Airbyte loop in D-018) | One rule | More capacity reserved for peaks | Contradicts D-018 (no CPU limit) |
| C. Requests only, no memory limit | Against EKS guidance: bursts beyond the request can OOM the node | One rule | Fewest nodes; risk of losing a node | Contradicts D-018 (memory limit = request) |

## Decision

- **Recommended:** A, because memory sized from the peak keeps a JVM startup from being OOM-killed,
  and CPU sized from p95 without a limit lets startups use spare CPU.
- **Chosen:** A
- **Reason:** follows the recommendation.
- **Supersedes:** D-018, whose measure-then-set approach this rule completes.

## Sources

- [EKS Best Practices: data plane (no CPU limits; memory requests equal to limits)](https://docs.aws.amazon.com/eks/latest/best-practices/data-plane.html)
- [EKS Best Practices: Karpenter (limits not considered in scheduling and consolidation)](https://docs.aws.amazon.com/eks/latest/best-practices/karpenter.html)
- [AWS Prescriptive Guidance: CPU and memory right-sizing (p95 + 20%)](https://docs.aws.amazon.com/prescriptive-guidance/latest/eks-cost-optimization/cpu-and-memory-right-sizing.html)
- [Kubernetes: Pod quality of service classes](https://kubernetes.io/docs/concepts/workloads/pods/pod-qos/)
- Cluster on 2026-11-28: node `i-0060355b601a12b3a` NotReady ("Kubelet stopped posting node
  status"); 19 of its 25 pods with no requests
