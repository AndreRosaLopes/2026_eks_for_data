# 06 — Workload Resource Sizing: Plan

Status: Approved

## Objective

Every platform workload declares CPU and memory requests, and a memory limit equal to its memory
request, based on measured usage. EKS Auto Mode then sizes the nodes correctly, and a bring-up no
longer overloads a node, as happened on 2026-11-28. metrics-server stays in the cluster, so usage can
be measured again at any time and HPA or VPA remain possible later.

## Scope

- The metrics-server EKS community add-on, pinned, in `infra/aws/addons` (D-099)
- Measuring CPU per container with the platform idle, and memory at the startup peak of a
  bring-up (D-100); work peaks are corrected after the next bring-up
- Requests and memory limits for Argo CD, Velero, Airflow (components and log groomers), Polaris,
  the catalog Postgres, the Airflow Postgres, the Spark Operator, Airbyte (components), the source
  Postgres and DuckDB
- A custom NodePool for `m6a.large`, with `general-purpose` as the fallback
- A sizing rule that supersedes D-018
- Every verification is automated and run by Claude: no manual check

## Out of Scope

- HPA, VPA or any other autoscaler configuration
- Prometheus and Grafana (a later phase)
- Spark driver and executor requests (they live in the `SparkApplication` files under `pipelines/`)
- AWS-managed add-ons (`snapshot-controller`, metrics-server itself)
- Job pods (Airflow tasks and jobs, Airbyte syncs): no idle measurement; measured after the next
  bring-up (D-097)
- The Airbyte database: the Airbyte 2.4.0 chart has no `resources` field for it
- Replica counts and in-place pod resize
- Azure and GCP deployments

## Done When

Every check is run automatically by Claude:

- `kubectl top pods -A` works after every `up.sh`
- Every container listed in the scope has CPU and memory requests and a memory limit equal to its
  memory request; only the Airbyte database and job pods are BestEffort
- After a bring-up, the platform pods run on `m6a-large` nodes
- A full `down.sh` and `up.sh` (continue) brings all 10 Argo CD applications to Healthy, with no node
  NotReady, no OOMKilled container and no eviction for node pressure
- On that environment, an Airbyte sync and the Spark DAG run complete
- Each value traces to a measurement recorded in the step spec

## Decisions

- [D-090 — metrics-server Installation](../../docs/decisions/090-metrics-server-installation.md)
- [D-091 — How Resource Usage Is Measured](../../docs/decisions/091-resource-usage-measurement.md)
- [D-092 — Resource Sizing Rule](../../docs/decisions/092-resource-sizing-rule.md)
- [D-093 — Measurement Scenarios](../../docs/decisions/093-measurement-scenarios.md)
- [D-094 — Where the Sampling Lives](../../docs/decisions/094-sampling-location.md)
- [D-095 — Node Instance Type for the Platform](../../docs/decisions/095-node-instance-type.md)
- [D-096 — Where the m6a.large NodePool Is Defined](../../docs/decisions/096-nodepool-location.md)
- [D-097 — Values for Containers Without a Usable Measurement](../../docs/decisions/097-unmeasured-container-values.md)
- [D-099 — Where the EKS Add-ons Are Created](../../docs/decisions/099-addon-location.md)
- [D-100 — Measuring Memory at Startup](../../docs/decisions/100-startup-memory-measurement.md)

**Divergences (principle 7):**

- D-018 is superseded by D-092.
- D-091 is superseded by D-093 on the scenarios (idle only); its sampling method is kept.
- D-093 is superseded by D-100 for memory (startup peak); its idle CPU values are kept.
- D-084 and D-090: the add-ons move from `infra/aws/cluster` to `infra/aws/addons` (D-099).
- README §3 has no phase 06 row; added in 06.01.
- Node pools moved from "Out of Scope" to "Scope" (D-095); job pods and the Airbyte database
  left the requests scope (D-097, chart limit).
- README §2 lists Prometheus and Grafana for observability; metrics-server does not replace them, and
  they stay a later phase.

## Steps

| # | Step | Status |
|---|---|---|
| 06.01 | [Roadmap](01-roadmap/spec.md): README §3, the phase 06 row added from this plan | Done |
| 06.02 | [metrics-server](02-metrics-server/spec.md): the pinned add-on in `infra/aws/cluster`; `kubectl top` works after `up.sh` | Done |
| 06.03 | [Measure](03-measure/spec.md): CPU and memory per container with the platform idle, recorded as p95 and peak | Done |
| 06.04 | [Requests and limits, end to end](04-requests-and-limits/spec.md): the D-092 values in the charts, manifests and Terraform; a full `down.sh` and `up.sh` cycle with every "Done When" check | In progress |

Left to the step specs: the exact chart value keys of each component, the sampling interval and
duration, and whether the sampling becomes a script in the repository.
