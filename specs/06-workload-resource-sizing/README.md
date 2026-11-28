[How to Run](../../HOW_TO_RUN.md) › 06 — Resource sizing: [Run](HOW_TO_RUN.md) | **Verify**

# 06 — Workload Resource Sizing: How to Verify

Every platform workload declares CPU and memory requests, and a memory limit equal to its memory
request, measured from real usage, so EKS Auto Mode sizes the nodes and a bring-up no longer
overloads a node. The end-to-end verification proves the phase [Done When](plan.md#done-when).

## Prerequisites and Access

- [How to Run, 2. Prerequisites](../../HOW_TO_RUN.md#2-prerequisites)
- [How to Run, 4. Access](../../HOW_TO_RUN.md#4-access): the services this phase uses

## Step Verification

### 06.01 — Roadmap

1. Open [README §3](../../README.md#3-phases) and [How to Run, 1. Phases](../../HOW_TO_RUN.md#1-phases).
   - Expected result: the phase 06 row sits after phase 05 in both, and the Run and Verify links of
     the How to Run row open this page and the phase [Run](HOW_TO_RUN.md) page.

## End-to-End Verification

Written on the last step.

## Teardown

The whole environment: [How to Run, 3.5 Turn Off](../../HOW_TO_RUN.md#35-turn-off). Each step's own
teardown is in its spec:

- [06.01 — Roadmap](01-roadmap/spec.md#teardown)
