# D-090 — metrics-server Installation

Status: Accepted
Date: 2026-11-28
Phase: specs/06-workload-resource-sizing

## Context

Sizing the workloads ([D-092](092-resource-sizing-rule.md)) needs their real CPU and memory usage,
which Kubernetes serves through the Metrics API. EKS Auto Mode does not include metrics-server, the
component behind that API: `kubectl top` fails with "Metrics API not available". AWS offers it as a
community add-on (`owner: community`, no IAM role or service account setup); for Kubernetes 1.36 the
default version is `v0.9.1-eksbuild.2`, which supports `auto` compute. AKS and GKE ship
metrics-server as part of the cluster. It stays installed after the measurement, so usage can be
measured again and HPA or VPA remain possible later.

Discarded: the upstream `kubectl apply` manifest, because AWS is archiving those instructions and a
manual install is not reproducible.

## Alternatives

| Alternative | Best Practices | Simplicity | Cost | Consistency with the Whole |
|---|---|---|---|---|
| A. EKS community add-on, pinned `v0.9.1-eksbuild.2`, in `infra/aws/cluster` | The install path AWS documents | One add-on entry next to `snapshot-controller` | One small pod | Meets D-084 (add-ons in `cluster`, pinned); equivalent to the built-in metrics-server of AKS and GKE |
| B. Upstream Helm chart as an Argo CD Application | Upstream's own install method | One more Application and its values | Same | First cluster add-on outside `infra/aws/cluster` |

## Decision

- **Recommended:** A, because it is the AWS path and follows the existing add-on pattern at the same
  cost.
- **Chosen:** A
- **Reason:** follows the recommendation.

## Sources

- [Amazon EKS: community add-ons](https://docs.aws.amazon.com/eks/latest/userguide/community-addons.html)
- [Amazon EKS: view resource usage with the Kubernetes Metrics Server](https://docs.aws.amazon.com/eks/latest/userguide/metrics-server.html)
- [AKS: configure Metrics Server VPA](https://learn.microsoft.com/azure/aks/use-metrics-server-vertical-pod-autoscaler)
- [GKE: best practices for cost-optimized Kubernetes applications](https://docs.cloud.google.com/architecture/best-practices-for-running-cost-effective-kubernetes-applications-on-gke)
- AWS CLI `eks describe-addon-versions --addon-name metrics-server --kubernetes-version 1.36`
  (us-east-1, 2026-11-28): `owner: community`; default `v0.9.1-eksbuild.2`; compute `ec2`, `hybrid`,
  `auto`, `fargate`
