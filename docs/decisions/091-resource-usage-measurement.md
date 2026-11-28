# D-091 — How Resource Usage Is Measured

Status: Superseded by D-093
Date: 2026-11-28
Phase: specs/06-workload-resource-sizing

## Context

The sizing rule ([D-092](092-resource-sizing-rule.md)) needs the p95 and peak CPU and memory of each
container. The EKS Best Practices guide recommends the Vertical Pod Autoscaler (VPA) in auditing
mode to suggest requests; GKE asks for at least 24 hours of history, ideally a week. The lab
environment lives a few hours and is destroyed on every Turn Off. The VPA is not an EKS add-on
(`describe-addon-versions` returns nothing for it); it is an add-on on AKS and built in on GKE. The
node lost on 2026-11-28 failed during a bring-up, when every service starts at once.

## Alternatives

| Alternative | Best Practices | Simplicity | Cost | Consistency with the Whole |
|---|---|---|---|---|
| A. Sample `kubectl top` per container during four scenarios (bring-up, idle, Airbyte sync, Spark DAG run); keep p95 and peak | Accepted: the EKS guide sizes requests from usage observed under realistic load | One sampling loop; no new component | Zero | `kubectl top` works the same on EKS, AKS and GKE |
| B. VPA in `Off` mode; read its recommendations | Recommended by AWS and GCP, but assumes days of history the lab cannot provide | A component to install (Helm) and one VPA object per workload | Recommender pods | Available on all three clouds |
| C. Prometheus + Grafana | Full usage history | A whole observability stack | Several pods and a volume | README Observability layer, planned as a later phase |

## Decision

- **Recommended:** A, because B's advantage depends on long history that a few-hour environment does
  not have, and A captures the bring-up peak that caused the failure, with no new component.
- **Chosen:** A
- **Reason:** follows the recommendation.

## Sources

- [EKS Best Practices: compute and autoscaling (cost optimization)](https://docs.aws.amazon.com/eks/latest/best-practices/cost-opt-compute.html)
- [EKS Best Practices: CPU inference and orchestration (sizing from observed usage)](https://docs.aws.amazon.com/eks/latest/best-practices/aiml-cpu-inference.html)
- [GKE: cost optimization best practices (VPA history)](https://docs.cloud.google.com/kubernetes-engine/docs/best-practices/cost-optimization)
- [GKE: vertical Pod autoscaling](https://docs.cloud.google.com/kubernetes-engine/docs/concepts/verticalpodautoscaler)
- [Kubernetes: vertical Pod autoscaling](https://kubernetes.io/docs/concepts/workloads/autoscaling/vertical-pod-autoscale/)
- AWS CLI `eks describe-addon-versions --addon-name vertical-pod-autoscaler --kubernetes-version 1.36`
  (us-east-1, 2026-11-28): no add-on returned
