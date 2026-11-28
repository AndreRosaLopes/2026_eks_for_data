[How to Run](../../HOW_TO_RUN.md) › 06 — Resource sizing: **Run** | [Verify](README.md)

# 06 — Workload Resource Sizing: How to Run

What to execute in this phase, once the environment is up. The checks and expected results are in
[Verify](README.md).

## Prerequisites

- The environment up: [How to Run, 3.1 Bring Up](../../HOW_TO_RUN.md#31-bring-up); Argo CD shows the
  phase services **Synced** and **Healthy**.

## 1. Measure Resource Usage

Samples the CPU and memory of every container in the platform namespaces with metrics-server, one
sample every 15 s, for 10 minutes by default (the first argument, in minutes). It then prints one
row per container: p95 CPU, peak memory, and the values the sizing rule gives
([D-092](../../docs/decisions/092-resource-sizing-rule.md)). Read-only and safe to run again;
the raw samples are not kept ([06.03 design](03-measure/spec.md#design)).

```bash
./scripts/measure-usage.sh
```
