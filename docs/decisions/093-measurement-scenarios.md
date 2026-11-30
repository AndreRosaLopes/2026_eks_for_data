# D-093 — Measurement Scenarios

Status: Superseded by D-100 (for memory; the idle CPU values are kept)
Date: 2026-11-28
Phase: specs/06-workload-resource-sizing

## Context

[D-091](091-resource-usage-measurement.md) chose to sample `kubectl top` per container in four
scenarios: bring-up, idle, an Airbyte sync and the Spark DAG run. Memory is the value that matters:
under [D-092](092-resource-sizing-rule.md) the memory limit equals the request, so a value below a
container's highest use gets it OOM-killed in a loop. CPU has no limit and uses p95, so short peaks
do not change it. The running cluster has every service up for about 90 minutes, and metrics-server
reports usage every 15 s. JVM services (Airbyte, Polaris) rarely return memory, so their current use
is close to their highest so far (not verified). Step 06.04 ends with a full `down.sh` + `up.sh` cycle
that checks for OOMKilled containers.

## Alternatives

| Alternative | Best Practices | Simplicity | Cost | Consistency with the Whole |
|---|---|---|---|---|
| A. Idle now, plus an Airbyte sync and the Spark DAG run; startup checked by the 06.04 cycle | No official best practice on scenarios: the EKS guide only says to size from usage under realistic load (checked: EKS Best Practices, data plane and cost pages) | One sampling session of about 30–40 minutes | No extra environment time | Covers the work peaks D-091 named |
| B. Also restart each namespace to capture the startup peak | No official best practice (same sources) | About 30 more minutes | Same | Covers every D-091 scenario |
| C. Idle now only; startup and work peaks corrected after the next bring-up | No official best practice (same sources) | One sampling session of about 10 minutes | Same | Drops two of D-091's scenarios; values below a work peak show up as OOMKilled at the next run |

## Decision

- **Recommended:** A, because the work peaks (sync, DAG) are the likely memory maximum, and the 06.04
  cycle covers startup at no extra cost.
- **Chosen:** C
- **Reason:** the user prefers to size now from current usage and correct any value after the next
  bring-up. It differs from the recommendation: it accepts the risk that a container OOM-kills during
  a sync, a DAG run or startup until its value is corrected.
- **Supersedes:** D-091 on the scenarios; its method (`kubectl top` sampling, p95 and peak) is kept.

## Sources

- [EKS Best Practices: CPU inference and orchestration (size from observed usage under realistic load)](https://docs.aws.amazon.com/eks/latest/best-practices/aiml-cpu-inference.html)
- [EKS Best Practices: data plane](https://docs.aws.amazon.com/eks/latest/best-practices/data-plane.html)
- [metrics-server FAQ (metric resolution)](https://github.com/kubernetes-sigs/metrics-server/blob/master/FAQ.md)
- Cluster on 2026-11-28: metrics-server arguments include `--metric-resolution=15s`
