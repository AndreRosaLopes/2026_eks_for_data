# D-096 — Where the m6a.large NodePool Is Defined

Status: Accepted
Date: 2026-11-28
Phase: specs/06-workload-resource-sizing

## Context

The NodePool from [D-095](095-node-instance-type.md) is a Kubernetes object: the EKS API only
enables or disables the built-in NodePools (`general-purpose`, `system`) at cluster creation, so a
custom NodePool can only be created once the cluster exists. It only affects nodes created after
it. `up.sh` applies the cluster (which also creates the metrics-server and snapshot-controller
add-ons), then Velero (`infra/aws/backup`), then Argo CD (`infra/aws/gitops`), which syncs every
file in `platform/aws` through the root Application `platform`. The add-on pods therefore always
start on a `general-purpose` node. `down.sh` deletes the `platform` Application first, and that
cascade deletes everything Argo CD synced (it already deleted the StorageClass, which `down.sh`
re-applies); deleting a NodePool removes its nodes.

Discarded: a Terraform `kubernetes_manifest` in `infra/aws/cluster`, because the NodePool type does
not exist until the cluster does, so the first `plan` fails, and HashiCorp advises keeping cluster
creation apart from Kubernetes resources.

## Alternatives

| Alternative | Best Practices | Simplicity | Cost | Consistency with the Whole |
|---|---|---|---|---|
| A. `infra/aws/cluster/nodepool.yaml`, applied by `up.sh` with `kubectl` right after the cluster, before Velero and Argo CD | No official best practice (checked: EKS Auto Mode node pool page, EKS Best Practices Karpenter page) | One `kubectl apply`; `kubectl` points to the cluster before Velero; `down.sh` unchanged | Velero, Argo CD and every service start on m6a.large | Meets D-077 (`up.sh`/`down.sh` order); outside Argo CD, like the namespaces and Secrets `up.sh` creates |
| B. `platform/aws/nodepool.yaml`, synced by Argo CD like the StorageClass | No official best practice (same sources) | `up.sh` unchanged; `down.sh` must re-apply the NodePool, because the `platform` cascade deletes it and its nodes before the backup | Velero and Argo CD start on `general-purpose` | Meets D-032; a second StorageClass-style workaround in `down.sh` |

## Decision

- **Recommended:** A. With no official best practice, simplicity decides (principle 2): the NodePool
  exists before every workload pod, and `down.sh` stays unchanged.
- **Chosen:** A
- **Reason:** follows the recommendation. The add-on pods still start on a `general-purpose` node;
  consolidation is expected to move them to the m6a.large nodes and remove that node (inferred,
  not verified); otherwise it costs about US$ 0.0765/h until `down.sh`.

## Sources

- [Amazon EKS: create a node pool for EKS Auto Mode](https://docs.aws.amazon.com/eks/latest/userguide/create-node-pool.html)
- [EKS Best Practices: Karpenter](https://docs.aws.amazon.com/eks/latest/best-practices/karpenter.html)
- [Karpenter: disruption](https://karpenter.sh/docs/concepts/disruption/)
- `scripts/up.sh` and `scripts/down.sh` (order of roots; StorageClass re-apply)
