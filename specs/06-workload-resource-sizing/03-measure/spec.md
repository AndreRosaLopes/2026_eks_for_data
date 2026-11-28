# 06.03 — Measure: Specification

Status: Implemented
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
| 1 | Automated | Script is valid | `bash -n scripts/measure-usage.sh` | No syntax error | Pass |
| 2 | Automated | Sampling runs for its duration | `./scripts/measure-usage.sh` with the default 10 minutes | At least 35 samples for each container | Pass: 40 samples for every container |
| 3 | Automated | Every running platform container is measured | Compare the output with `kubectl get pods` in the eight namespaces | Every running container appears in the output | Pass: 30 running containers, 30 rows |
| 4 | Automated | Values recorded | Read the results table of this spec | Each measured container has p95 CPU, peak memory and its two D-092 values | Pass: 30 rows in [Results](#results) |
| 5 | Automated | No secrets | `grep` for passwords, keys and tokens in the script | None | Pass: none (the only matches are the awk variable `key`) |

## Results

Idle measurement on 2026-11-28, 17:30–17:53 (UTC−3), 40 samples per container, every service up
for about 3 hours. This run took a sample about every 35 s, because the first version of the script
made one `kubectl top` call per namespace (20 s per round); the script was then changed to one call
per sample with the wait reduced by the call time, so samples are 15 s apart. For idle usage the
spacing does not change the result.

| Namespace | Pod | Container | Samples | p95 CPU | Peak memory | CPU request | Memory request = limit |
|---|---|---|---|---|---|---|---|
| airbyte | airbyte-cron-5b9d456f4-c6ffw | airbyte-cron | 40 | 5m | 505Mi | 6m | 606Mi |
| airbyte | airbyte-db-0 | airbyte-db-container | 40 | 7m | 82Mi | 9m | 99Mi |
| airbyte | airbyte-manifest-server-77ffc7f959-d7bbz | airbyte-manifest-server | 40 | 3m | 122Mi | 4m | 147Mi |
| airbyte | airbyte-server-fd5bf9ff6-2pq6n | airbyte-server-container | 40 | 7m | 646Mi | 9m | 776Mi |
| airbyte | airbyte-temporal-74cc875b76-vs926 | airbyte-temporal | 40 | 17m | 100Mi | 21m | 120Mi |
| airbyte | airbyte-worker-859cd86655-clf97 | airbyte-worker-container | 40 | 3m | 481Mi | 4m | 578Mi |
| airbyte | airbyte-workload-api-server-5b599f6559-jc8hq | airbyte-workload-api-server-container | 40 | 8m | 375Mi | 10m | 450Mi |
| airbyte | airbyte-workload-launcher-7df4f66948-6q9t7 | airbyte-workload-launcher-container | 40 | 6m | 354Mi | 8m | 425Mi |
| airflow | airflow-api-server-86c5db9d58-6lrqp | api-server | 40 | 4m | 259Mi | 5m | 311Mi |
| airflow | airflow-dag-processor-7588cc9578-c2m5q | dag-processor | 40 | 264m | 506Mi | 317m | 608Mi |
| airflow | airflow-dag-processor-7588cc9578-c2m5q | dag-processor-log-groomer | 40 | 0m | 4Mi | 0m | 5Mi |
| airflow | airflow-postgres-0 | postgres | 40 | 25m | 53Mi | 30m | 64Mi |
| airflow | airflow-scheduler-6f7c57c8c8-87xtm | scheduler | 40 | 295m | 597Mi | 354m | 717Mi |
| airflow | airflow-scheduler-6f7c57c8c8-87xtm | scheduler-log-groomer | 40 | 0m | 1Mi | 0m | 2Mi |
| airflow | airflow-statsd-7f6f97bb45-hkp8k | statsd | 40 | 5m | 9Mi | 6m | 11Mi |
| airflow | airflow-triggerer-0 | triggerer | 40 | 214m | 477Mi | 257m | 573Mi |
| airflow | airflow-triggerer-0 | triggerer-log-groomer | 40 | 0m | 1Mi | 0m | 2Mi |
| argocd | argocd-application-controller-0 | application-controller | 40 | 35m | 262Mi | 42m | 315Mi |
| argocd | argocd-applicationset-controller-774ff8dc9f-r67bx | applicationset-controller | 40 | 2m | 38Mi | 3m | 46Mi |
| argocd | argocd-notifications-controller-57fc56dfc6-z4975 | notifications-controller | 40 | 2m | 26Mi | 3m | 32Mi |
| argocd | argocd-redis-5f55c85596-2f4zw | redis | 40 | 2m | 7Mi | 3m | 9Mi |
| argocd | argocd-repo-server-66cb5bfcd8-ql6ff | repo-server | 40 | 3m | 127Mi | 4m | 153Mi |
| argocd | argocd-server-7dd9b8fbc7-cxtdf | server | 40 | 2m | 39Mi | 3m | 47Mi |
| duckdb | duckdb-64579df79d-v9w7g | duckdb | 40 | 1m | 76Mi | 2m | 92Mi |
| polaris | polaris-579c9db88b-ghx99 | polaris | 40 | 3m | 225Mi | 4m | 270Mi |
| polaris | polaris-postgres-0 | postgres | 40 | 5m | 29Mi | 6m | 35Mi |
| postgres | postgres-0 | postgres | 40 | 6m | 25Mi | 8m | 30Mi |
| spark-operator | spark-operator-controller-5b49c5b78d-49djf | spark-operator-controller | 40 | 2m | 14Mi | 3m | 17Mi |
| spark-operator | spark-operator-webhook-8fc8d5d55-mgg7l | spark-operator-webhook | 40 | 2m | 17Mi | 3m | 21Mi |
| velero | velero-5f9dcd85b4-hg5fw | velero | 40 | 12m | 67Mi | 15m | 81Mi |

Not measured (not running while idle; decided in 06.04): Airflow task pods, Airbyte sync job pods,
the Airflow `create-user` and migration jobs.

## Teardown

No resource incurs cost.
