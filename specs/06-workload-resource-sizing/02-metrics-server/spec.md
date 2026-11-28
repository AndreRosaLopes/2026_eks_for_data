# 06.02 — metrics-server: Specification

Status: Approved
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
| 1 | Automated | Only the add-on changes | `terraform plan` on `infra/aws/cluster` | One resource to add (`aws_eks_addon` for `metrics-server`); nothing to change or destroy | Pending |
| 2 | Automated | Add-on installed and pinned | `terraform apply`, then `aws eks describe-addon` | Status `ACTIVE`, version `v0.9.1-eksbuild.2` | Pending |
| 3 | Automated | Metrics API serves node usage | `kubectl top nodes` | CPU and memory for every `Ready` node | Pending |
| 4 | Automated | Metrics API serves pod usage | `kubectl top pods -A` | CPU and memory for the platform pods | Pending |
| 5 | Automated | Every bring-up installs it | `terraform plan` on `infra/aws/cluster` after the apply | No changes: the add-on is part of the cluster root that `up.sh` applies | Pending |

## Teardown

Destroyed with the cluster by `./scripts/down.sh` (`infra/aws/cluster`). No resource of its own
incurs cost beyond one small pod on the existing nodes.
