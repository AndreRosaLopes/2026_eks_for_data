# D-097 — Values for Containers Without a Usable Measurement

Status: Accepted
Date: 2026-11-28
Phase: specs/06-workload-resource-sizing

## Context

[D-092](092-resource-sizing-rule.md) turns each measurement into a request (CPU p95 + 20%; memory
peak + 20%, with the memory limit equal to the request). Two cases have no usable measurement:

- **Too small:** the three Airflow log groomers (sidecars that delete old logs every few minutes)
  measured 0m CPU and 1–4Mi memory while idle. With the memory limit equal to the request, a 2Mi
  limit can OOM-kill them when they run.
- **Not running while idle:** Airflow task pods, Airbyte sync job pods, and the Airflow `create-user`
  and migration jobs.

AWS says every workload should have requests, and Karpenter sizes nodes from them. Step 06.04 runs
an Airbyte sync and the Spark DAG on the new environment.

## Alternatives

| Alternative | Best Practices | Simplicity | Cost | Consistency with the Whole |
|---|---|---|---|---|
| A. Run a sync and the DAG now (~20 min), measure the job pods, then set their values; floor of 10m CPU and 32Mi memory for too-small values | Best practice: every workload with requests from observed usage (EKS Best Practices, data plane) | One more measurement session | ~20 min of environment time | Meets D-092 and D-093 |
| B. Interim values copied from the closest measured container (+20%), re-measured during 06.04's sync and DAG run; same floor | Accepted practice: requests set at once, from estimates until the re-measurement | Estimates now, correction in the same step | None now | Meets D-092; D-093 accepts correcting values after a run |
| C. No requests for job pods; same floor | Against best practice: pods without requests are invisible to Karpenter (EKS Best Practices, Karpenter) | Nothing to estimate | None | Contradicts the plan's "Done When" (no BestEffort pod) |
| D. Only the values measured in 06.03, as written in its results; no floor, no estimates | Against best practice for the job pods (no requests); the log groomers get the 06.03 values as measured | Nothing to add or estimate | None | Meets D-092 and D-093 (correct after the next bring-up); narrows the plan's "Done When" to the measured containers |

## Decision

- **Recommended:** A, because it is the best practice (every value from observed usage) at a cost of
  about 20 minutes on the cluster that is already up.
- **Chosen:** D
- **Reason:** the user chose to apply exactly the values measured and recorded in the 06.03 results.
  It differs from the recommendation: the job pods keep no requests, and the log groomers get the
  measured values (0m CPU; 2–5Mi memory, limit included), which may OOM-kill them when they run.
  Both are corrected after the next bring-up, as D-093 provides.

## Sources

- [EKS Best Practices: data plane (requests for every workload)](https://docs.aws.amazon.com/eks/latest/best-practices/data-plane.html)
- [EKS Best Practices: Karpenter (nodes sized from requests)](https://docs.aws.amazon.com/eks/latest/best-practices/karpenter.html)
- [06.03 results](../../specs/06-workload-resource-sizing/03-measure/spec.md#results)
