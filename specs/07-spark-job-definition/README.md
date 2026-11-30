[How to Run](../../HOW_TO_RUN.md) › 07 — Spark job definition: [Run](HOW_TO_RUN.md) | **Verify**

# 07 — Spark Job Definition: How to Verify

Every Spark job is defined in one place, a Python helper: Airflow tasks name the script they run, a
generic DAG runs any script by hand, and the same helper prints the `SparkApplication` for
`kubectl apply`. Every check of this phase is automated and run by the agent; this page records
them. The end-to-end verification proves the phase [Done When](plan.md#done-when).

## Prerequisites and Access

- [How to Run, 2. Prerequisites](../../HOW_TO_RUN.md#2-prerequisites)
- [How to Run, 4. Access](../../HOW_TO_RUN.md#4-access): the services this phase uses

## Step Verification

### 07.01 — Roadmap

No manual check: this step only updates the roadmap in [README §3](../../README.md#3-phases)
([spec](01-roadmap/spec.md)).

## End-to-End Verification

Written on the last step.

## Teardown

The whole environment: [How to Run, 3.5 Turn Off](../../HOW_TO_RUN.md#35-turn-off). Each step's own
teardown is in its spec:

- [07.01 — Roadmap](01-roadmap/spec.md#teardown)
