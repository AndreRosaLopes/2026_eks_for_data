# 06.03 — Measure: Specification

Status: Approved
Phase: [06 — Workload Resource Sizing](../plan.md)

## Design

| Component | Configuration | ADR |
|---|---|---|
| `scripts/measure-usage.sh` | Samples `kubectl top pods --containers` in the platform namespaces | [D-094](../../../docs/decisions/094-sampling-location.md) |
| Sampling interval | 15 s, the metrics-server resolution (`--metric-resolution=15s`) | [D-090](../../../docs/decisions/090-metrics-server-installation.md) |
| Sampling duration | 10 minutes by default (about 40 samples); a parameter of the script | [D-093](../../../docs/decisions/093-measurement-scenarios.md) |
| Scenario | Platform idle, in the running cluster | [D-093](../../../docs/decisions/093-measurement-scenarios.md) |
| Namespaces | `airbyte`, `airflow`, `argocd`, `duckdb`, `polaris`, `postgres`, `spark-operator`, `velero` | — |
| Excluded | `kube-system` (AWS-managed add-ons) | [Plan, Out of Scope](../plan.md#out-of-scope) |
| Script output | Per container: sample count, p95 CPU, peak memory | [D-092](../../../docs/decisions/092-resource-sizing-rule.md) |
| Results in this spec | Per container: p95 CPU, peak memory, and the D-092 values (CPU request = p95 + 20%; memory request = limit = peak + 20%), rounded up to whole `m` and `Mi` | [D-092](../../../docs/decisions/092-resource-sizing-rule.md) |
| Raw samples | Printed by the script only; not stored | — |
| Containers not running while idle | Airflow task pods, Airbyte sync job pods, the Airflow `create-user` and migration jobs: listed as "not measured"; their values are decided in 06.04 | [D-093](../../../docs/decisions/093-measurement-scenarios.md) |

## Files

| File | Change |
|---|---|
| `scripts/measure-usage.sh` | Create: the sampling script |
| `specs/06-workload-resource-sizing/HOW_TO_RUN.md` | Modify: section "1. Measure Resource Usage" with the command |
| `specs/06-workload-resource-sizing/README.md` | Modify: 06.03 section with the expected results |
| `specs/06-workload-resource-sizing/03-measure/spec.md` | Modify: the results table |
| `specs/06-workload-resource-sizing/plan.md` | Modify: step status |

## Verification Plan

No manual check: by the user's decision, every check of this phase is automated and run by the
agent.

| # | Type | Check | Command or Action | Expected Result | Result |
|---|---|---|---|---|---|
| 1 | Automated | Script is valid | `bash -n scripts/measure-usage.sh` | No syntax error | Pending |
| 2 | Automated | Sampling runs for its duration | `./scripts/measure-usage.sh` with the default 10 minutes | At least 35 samples for each container | Pending |
| 3 | Automated | Every running platform container is measured | Compare the output with `kubectl get pods` in the eight namespaces | Every running container appears in the output | Pending |
| 4 | Automated | Values recorded | Read the results table of this spec | Each measured container has p95 CPU, peak memory and its two D-092 values | Pending |
| 5 | Automated | No secrets | `grep` for passwords, keys and tokens in the script | None | Pending |

## Teardown

No resource incurs cost.
