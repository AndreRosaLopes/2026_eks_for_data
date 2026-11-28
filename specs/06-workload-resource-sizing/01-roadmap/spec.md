# 06.01 — Roadmap: Specification

Status: Implemented
Phase: [06 — Workload Resource Sizing](../plan.md)

## Design

| Component | Configuration | ADR |
|---|---|---|
| README §3, new phase 06 row, "Phase" column | "**Resource sizing:** every workload declares requests measured from real usage" | [D-092](../../../docs/decisions/092-resource-sizing-rule.md) |
| README §3, new phase 06 row, "Initial idea of steps" column | "metrics-server; measure usage; requests and limits, end to end" | [D-090](../../../docs/decisions/090-metrics-server-installation.md), [D-091](../../../docs/decisions/091-resource-usage-measurement.md) |
| Home How to Run, "1. Phases" | New row for phase 06: status "In progress (06.01 done)", links to Run and Verify | — |
| Phase 06 Run page | Created from the template; nothing to run yet | — |
| Phase 06 Verify page | Created from the template; the 06.01 section says it has no manual check | — |

## Files

| File | Change |
|---|---|
| `README.md` | Modify: §3, new phase 06 row |
| `HOW_TO_RUN.md` | Modify: "1. Phases", new phase 06 row |
| `specs/06-workload-resource-sizing/HOW_TO_RUN.md` | Create: Run page from the template |
| `specs/06-workload-resource-sizing/README.md` | Create: Verify page from the template |
| `specs/06-workload-resource-sizing/plan.md` | Modify: step status |

## Verification Plan

No manual check: by the user's decision, every check of this phase is automated and run by the
agent, so this step skips the "at least one Manual check" rule.

| # | Type | Check | Command or Action | Expected Result | Result |
|---|---|---|---|---|---|
| 1 | Automated | Roadmap row added | `grep` the phase 06 row in `README.md` | The steps column lists the three ideas of 06.02 to 06.04 | Pass: row at README.md line 40 lists the three ideas |
| 2 | Automated | Phase pages linked | Check that the Run and Verify links in the home phase 06 row point to existing files | Both files exist | Pass: both files exist |
| 3 | Automated | Roadmap reads correctly | Compare the line numbers of the phase 05 and 06 rows in `README.md` and `HOW_TO_RUN.md`; resolve the links of the phase pages | The phase 06 row comes right after phase 05; every link resolves | Pass: README.md lines 39 and 40, HOW_TO_RUN.md lines 20 and 21; all links resolve |

## Teardown

No resource incurs cost.
