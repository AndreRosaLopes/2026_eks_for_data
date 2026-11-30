# 06.04 — Requests and Limits, End to End: Specification

Status: Approved
Phase: [06 — Workload Resource Sizing](../plan.md)

## Design

| Component | Configuration | ADR |
|---|---|---|
| NodePool `m6a-large` | Requirement `node.kubernetes.io/instance-type` In `m6a.large`; on-demand; NodeClass `default` | [D-095](../../../docs/decisions/095-node-instance-type.md) |
| NodePool `m6a-large` | `weight` 100; `general-purpose` kept as the fallback | [D-095](../../../docs/decisions/095-node-instance-type.md) |
| NodePool `m6a-large` | File `infra/aws/cluster/nodepool.yaml` | [D-096](../../../docs/decisions/096-nodepool-location.md) |
| `up.sh` | `kubectl` points to the cluster right after `infra/aws/cluster`, then applies the NodePool, before Velero and Argo CD | [D-096](../../../docs/decisions/096-nodepool-location.md) |
| `down.sh` | Unchanged: the NodePool goes with the cluster | [D-096](../../../docs/decisions/096-nodepool-location.md) |
| EKS add-ons (snapshot controller, metrics-server) | Own root `infra/aws/addons` instead of `infra/aws/cluster`, applied after the NodePool and before Velero, so the first nodes are m6a.large | [D-099](../../../docs/decisions/099-addon-location.md) |
| Value rule | CPU request = p95 + 20%, no CPU limit; memory request = memory limit = peak + 20%, from the [06.03 results](../03-measure/spec.md#results) | [D-092](../../../docs/decisions/092-resource-sizing-rule.md) |
| Memory measured at startup | At the next bring-up every memory limit is removed (requests kept); once every application is Healthy, one `memory.peak` read per container; memory request = limit = the higher of the 06.03 value and that peak + 20%, recorded in [Results](#results); containers that cannot be read keep their 06.03 value; CPU values unchanged | [D-100](../../../docs/decisions/100-startup-memory-measurement.md) |
| Argo CD controller (`controller.resources`, `infra/aws/gitops/argocd.tf`) | 42m CPU; 643Mi memory | D-092 |
| Argo CD repo server (`repoServer.resources`) | 4m CPU; 162Mi memory | D-092 |
| Argo CD server (`server.resources`) | 3m CPU; 59Mi memory | D-092 |
| Argo CD ApplicationSet controller (`applicationSet.resources`) | 3m CPU; 47Mi memory | D-092 |
| Argo CD notifications controller (`notifications.resources`) | 3m CPU; 32Mi memory | D-092 |
| Argo CD Redis (`redis.resources`) | 3m CPU; 11Mi memory | D-092 |
| Velero (`resources`, `infra/aws/backup/velero.tf`) | 15m CPU; 81Mi memory | D-092 |
| Airflow scheduler (`scheduler.resources`, `platform/aws/airflow.yaml`) | 354m CPU; 734Mi memory | D-092 |
| Airflow dag-processor (`dagProcessor.resources`) | 317m CPU; 786Mi memory | D-092 |
| Airflow triggerer (`triggerer.resources`) | 257m CPU; 594Mi memory | D-092 |
| Airflow api-server (`apiServer.resources`) | 5m CPU; 371Mi memory | D-092 |
| Airflow statsd (`statsd.resources`) | 6m CPU; 13Mi memory | D-092 |
| Airflow log groomers (`scheduler`/`triggerer`/`dagProcessor` `.logGroomerSidecar.resources`) | 0m CPU; 5Mi, 4Mi and 5Mi memory | [D-097](../../../docs/decisions/097-unmeasured-container-values.md) |
| Airflow Postgres (`platform/aws/airflow-postgres/airflow-postgres.yaml`) | 30m CPU; 75Mi memory | D-092 |
| Polaris (`resources`, `platform/aws/polaris.yaml`) | 4m CPU; 270Mi memory | D-092 |
| Catalog Postgres (`platform/aws/polaris-postgres/polaris-postgres.yaml`) | 6m CPU; 44Mi memory | D-092 |
| Source Postgres (`platform/aws/postgres/postgres.yaml`) | 8m CPU; 48Mi memory (replaces 250m/1Gi) | D-092 |
| DuckDB (`platform/aws/duckdb/duckdb.yaml`) | 2m CPU; 467Mi memory (replaces 500m/2Gi) | D-092 |
| Spark Operator controller (`controller.resources`, `platform/aws/spark-operator.yaml`) | 3m CPU; 19Mi memory | D-092 |
| Spark Operator webhook (`webhook.resources`) | 3m CPU; 24Mi memory | D-092 |
| Airbyte server, worker, workload launcher, workload API server, cron, manifest server, temporal (`platform/aws/airbyte.yaml`) | 9m/779Mi, 4m/578Mi, 8m/425Mi, 10m/468Mi, 6m/610Mi, 4m/157Mi, 21m/120Mi (replace the D-018 estimates) | D-092 |
| Airbyte database | No values: the Airbyte 2.4.0 chart has no `resources` field for it | — |
| Job pods (Airflow tasks and jobs, Airbyte syncs) | No values; measured after the next bring-up | [D-097](../../../docs/decisions/097-unmeasured-container-values.md) |
| Floor for too-small or query-driven values | None, by the user's decision: the log groomers, DuckDB and the source Postgres get their measured values (startup peak, D-100) | [D-097](../../../docs/decisions/097-unmeasured-container-values.md) |
| Value comments | Each file points to the 06.03 results instead of repeating the measurement | — |

## Files

| File | Change |
|---|---|
| `infra/aws/cluster/nodepool.yaml` | Create: the `m6a-large` NodePool |
| `scripts/up.sh` | Modify: point `kubectl` to the cluster and apply the NodePool before Velero; apply `infra/aws/addons` between them (D-099) |
| `infra/aws/cluster/eks.tf` | Modify: the `addons` block removed (D-099) |
| `infra/aws/addons/providers.tf`, `infra/aws/addons/addons.tf` | Create: root with the two EKS add-ons (D-099) |
| `scripts/down.sh` | Modify: destroy `infra/aws/addons` after `infra/aws/backup` (D-099) |
| `infra/aws/gitops/argocd.tf` | Modify: requests and memory limits of the six Argo CD components |
| `infra/aws/backup/velero.tf` | Modify: Velero requests and memory limit |
| `platform/aws/airflow.yaml` | Modify: Airflow components and log groomers |
| `platform/aws/airflow-postgres/airflow-postgres.yaml` | Modify: Airflow Postgres |
| `platform/aws/polaris.yaml` | Modify: Polaris |
| `platform/aws/polaris-postgres/polaris-postgres.yaml` | Modify: catalog Postgres |
| `platform/aws/postgres/postgres.yaml` | Modify: source Postgres |
| `platform/aws/duckdb/duckdb.yaml` | Modify: DuckDB |
| `platform/aws/spark-operator.yaml` | Modify: Spark Operator controller and webhook |
| `platform/aws/airbyte.yaml` | Modify: Airbyte components, values replaced |
| Same files as the values (`argocd.tf`, `velero.tf`, `platform/aws`) | Modify twice: memory limits removed before the measuring bring-up, then the startup values with the limits back (D-100) |
| `HOW_TO_RUN.md` | Modify: Appendix A.1, the NodePool step and the new `kubectl` position; new step 6 for the add-ons, later steps renumbered (D-099) |
| `docs/labs/lab_infrastructure_1.01.md` | Modify: skipping step 6 also skips the add-ons (D-099) |
| `specs/06-workload-resource-sizing/plan.md` | Modify: scope, out of scope and "Done When"; status |
| `specs/06-workload-resource-sizing/README.md` | Modify: 06.04 section and the end-to-end verification |

## Verification Plan

No manual check: by the user's decision, every check of this phase is automated and run by the
agent. Checks 1 to 3 run on the files. Checks 7 and 11 run at the measuring bring-up, with the
memory limits removed (D-100). Checks 4 to 6 and 8 to 10 run at the bring-up after it, with the
startup values.

| # | Type | Check | Command or Action | Expected Result | Result |
|---|---|---|---|---|---|
| 1 | Automated | NodePool created | `kubectl apply` of the NodePool, then `kubectl get nodepool m6a-large` | `Ready`, weight 100, instance type `m6a.large` | Pending |
| 2 | Automated | `up.sh` order | `bash -n` and the order of the commands in `scripts/up.sh` | NodePool applied after `infra/aws/cluster` and before `infra/aws/backup` | Pending |
| 3 | Automated | Only the values change | `terraform plan` on `infra/aws/gitops` and `infra/aws/backup` | Only the Argo CD and Velero Helm releases change, in their `resources` values | Pending |
| 4 | Automated | Values applied | After `apply` and the Argo CD sync, read each container's resources | Every container in the Design table has its CPU request and memory request = limit | Pending |
| 5 | Automated | No BestEffort among the sized pods | QoS class of the platform pods | Only the Airbyte database and job pods have no requests | Pending |
| 6 | Automated | Platform healthy on the current cluster | `kubectl -n argocd get applications`; restarts and `OOMKilled` after 15 minutes | 10 applications Healthy; no `OOMKilled` | Pending |
| 7 | Automated | Platform on m6a.large after a bring-up | Nodes and their NodePool after `up.sh` | Every node is m6a.large from the `m6a-large` NodePool, from the first node on (D-099) | Pass on 2026-11-30: the only two nodes (us-east-1a and us-east-1b) are m6a.large from `m6a-large`, created for the add-on pods; no other node during the bring-up; restore `Completed` |
| 8 | Automated | Bring-up with no overload | After `down.sh` and `up.sh`: applications, nodes, events | 10 applications Healthy; no node NotReady; no `OOMKilled`; no eviction for node pressure | Pending |
| 9 | Automated | Work runs | An Airbyte sync and the Spark DAG run | Both complete | Pending |
| 10 | Automated | Values hold under work | `scripts/measure-usage.sh` during check 9 | No container above its memory request; values above it are corrected (D-093) | Pending |
| 11 | Automated | Startup memory measured | Memory limits removed; `up.sh`; once every application is Healthy, read `memory.peak` in each container | A peak for every readable container, recorded in Results; new values = peak + 20% (D-100) | Pass on 2026-11-30: 10 applications Healthy; peaks read at 14:38Z for 29 containers (DuckDB through its CLI); see Results |

## Results

Startup memory peaks (check 11), read on 2026-11-30 at 14:38Z with no memory limit, after a
`down.sh` and `up.sh` (continue) with every application Healthy. New value = the higher of the
06.03 value and the peak + 20%, rounded up to MiB (D-092, D-100). CPU values are unchanged.

| Container | Startup peak | 06.03 value | New memory request = limit |
|---|---|---|---|
| Argo CD application-controller | 535.2Mi | 315Mi | 643Mi |
| Argo CD repo-server | 134.5Mi | 153Mi | 162Mi |
| Argo CD server | 48.6Mi | 47Mi | 59Mi |
| Argo CD applicationset-controller | 38.6Mi | 46Mi | 47Mi |
| Argo CD notifications-controller | 25.9Mi | 32Mi | 32Mi |
| Argo CD redis | 8.8Mi | 9Mi | 11Mi |
| Velero | not readable (no `cat`); 58Mi in `kubectl top` | 81Mi | 81Mi |
| Airflow api-server | 308.8Mi | 311Mi | 371Mi |
| Airflow scheduler | 611.4Mi | 717Mi | 734Mi |
| Airflow dag-processor | 654.7Mi | 608Mi | 786Mi |
| Airflow triggerer | 495.0Mi | 573Mi | 594Mi |
| Airflow statsd | 10.6Mi | 11Mi | 13Mi |
| Airflow scheduler log groomer | 3.4Mi | 2Mi | 5Mi |
| Airflow triggerer log groomer | 3.0Mi | 2Mi | 4Mi |
| Airflow dag-processor log groomer | 3.5Mi | 5Mi | 5Mi |
| Airflow Postgres | 62.5Mi | 64Mi | 75Mi |
| Polaris | 219.1Mi | 270Mi | 270Mi |
| Catalog Postgres | 36.1Mi | 35Mi | 44Mi |
| Source Postgres | 40.0Mi | 30Mi | 48Mi |
| DuckDB | 388.4Mi (read with `read_text` in the DuckDB CLI) | 92Mi | 467Mi |
| Spark Operator controller | 15.6Mi | 17Mi | 19Mi |
| Spark Operator webhook | 19.3Mi | 21Mi | 24Mi |
| Airbyte server | 649.2Mi | 776Mi | 779Mi |
| Airbyte worker | 439.0Mi | 578Mi | 578Mi |
| Airbyte workload launcher | 342.5Mi | 425Mi | 425Mi |
| Airbyte workload API server | 389.7Mi | 450Mi | 468Mi |
| Airbyte cron | 507.5Mi | 606Mi | 610Mi |
| Airbyte manifest server | 130.6Mi | 147Mi | 157Mi |
| Airbyte temporal | 88.2Mi | 120Mi | 120Mi |
| Airbyte database (no chart field) | 131.7Mi | — | — |

Restarts during this bring-up, none caused by memory (no limit was set): DuckDB 2 (`Unable to
connect to Postgres`, the source Postgres not up yet), Airbyte server 1 (exit 143) and workload
launcher 3 (exit 1), both while their dependencies started.

## Teardown

The NodePool goes with the cluster at `./scripts/down.sh`. The values are code: `git revert` restores
the previous ones.
