[How to Run](../../HOW_TO_RUN.md) › 06 — Resource sizing: [Run](HOW_TO_RUN.md) | **Verify**

# 06 — Workload Resource Sizing: How to Verify

Every platform workload declares CPU and memory requests, and a memory limit equal to its memory
request, measured from real usage, so EKS Auto Mode sizes the nodes and a bring-up no longer
overloads a node. Every check of this phase is automated and run by the agent; this page records
them. The end-to-end verification proves the phase [Done When](plan.md#done-when).

## Prerequisites and Access

- [How to Run, 2. Prerequisites](../../HOW_TO_RUN.md#2-prerequisites)
- [How to Run, 4. Access](../../HOW_TO_RUN.md#4-access): the services this phase uses

## Step Verification

### 06.01 — Roadmap

No manual check: this step only updates the roadmap in [README §3](../../README.md#3-phases)
([spec](01-roadmap/spec.md)).

### 06.02 — metrics-server

No manual check: every check is automated and was run by the agent
([spec, Verification Plan](02-metrics-server/spec.md#verification-plan)). Expected results:
`./scripts/up.sh` installs the `metrics-server` EKS add-on (`ACTIVE`, `v0.9.1-eksbuild.2`) with the
cluster, and `kubectl top nodes` and `kubectl top pods -A` show the CPU and memory of every node and
platform pod.

### 06.03 — Measure

No manual check: every check is automated and was run by the agent
([spec, Verification Plan](03-measure/spec.md#verification-plan)). Expected results:
[1. Measure Resource Usage](HOW_TO_RUN.md#1-measure-resource-usage) prints one row per running
container in the eight platform namespaces, each with about 40 samples, its p95 CPU, peak memory
and the two values of the sizing rule; the results are in the
[spec, Results](03-measure/spec.md#results).

## End-to-End Verification

Written on the last step.

## Teardown

The whole environment: [How to Run, 3.5 Turn Off](../../HOW_TO_RUN.md#35-turn-off). Each step's own
teardown is in its spec:

- [06.01 — Roadmap](01-roadmap/spec.md#teardown)
- [06.02 — metrics-server](02-metrics-server/spec.md#teardown)
- [06.03 — Measure](03-measure/spec.md#teardown)
