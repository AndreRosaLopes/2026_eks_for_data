# 06.02 — metrics-server: Specification

Status: Implemented
Phase: [06 — Workload Resource Sizing](../plan.md)

## Design

| Component | Configuration | ADR |
|---|---|---|
| `metrics-server` EKS add-on | In the `addons` map of `infra/aws/cluster/eks.tf`, next to `snapshot-controller` | [D-090](../../../docs/decisions/090-metrics-server-installation.md) |
| `metrics-server` EKS add-on | Version pinned to `v0.9.1-eksbuild.2` | [D-090](../../../docs/decisions/090-metrics-server-installation.md), [D-084](../../../docs/decisions/084-snapshot-controller-addon-version.md) |
| `metrics-server` EKS add-on | Default add-on configuration; no `configuration_values` | — |
| `up.sh` / `down.sh` | Unchanged: the add-on is created and destroyed with `infra/aws/cluster` | [D-077](../../../docs/decisions/077-persistent-data-root.md) |

## Files

| File | Change |
|---|---|
| `infra/aws/cluster/eks.tf` | Modify: add the pinned `metrics-server` add-on |
| `specs/06-workload-resource-sizing/README.md` | Modify: 06.02 section with the expected results |
| `specs/06-workload-resource-sizing/plan.md` | Modify: step status |

## Verification Plan

No manual check: by the user's decision, every check of this phase is automated and run by the
agent.

| # | Type | Check | Command or Action | Expected Result | Result |
|---|---|---|---|---|---|
| 1 | Automated | Only the add-on changes | `terraform plan` on `infra/aws/cluster` | One resource to add (`aws_eks_addon` for `metrics-server`); nothing to change or destroy | Pass: `module.eks.aws_eks_addon.this["metrics-server"]` will be created; 1 to add, 0 to change, 0 to destroy |
| 2 | Automated | Add-on installed and pinned | `terraform apply`, then `aws eks describe-addon` | Status `ACTIVE`, version `v0.9.1-eksbuild.2` | Pass: `ACTIVE`, `v0.9.1-eksbuild.2`; Deployment 2/2 ready, requests 100m/200Mi, memory limit 400Mi |
| 3 | Automated | Metrics API serves node usage | `kubectl top nodes` | CPU and memory for every `Ready` node | Pass: 3 nodes, 56m–137m CPU, 1920Mi–2440Mi memory (62–79%) |
| 4 | Automated | Metrics API serves pod usage | `kubectl top pods -A` | CPU and memory for the platform pods | Pass: 31 pods in every platform namespace |
| 5 | Automated | Every bring-up installs it | `terraform plan` on `infra/aws/cluster` after the apply | No changes: the add-on is part of the cluster root that `up.sh` applies | Pass: "No changes. Your infrastructure matches the configuration." |

## Teardown

Destroyed with the cluster by `./scripts/down.sh` (`infra/aws/cluster`). No resource of its own
incurs cost beyond one small pod on the existing nodes.
