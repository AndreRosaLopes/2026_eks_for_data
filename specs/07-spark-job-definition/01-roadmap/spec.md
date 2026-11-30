# 07.01 — Roadmap: Specification

Status: Implemented
Phase: [07 — Spark Job Definition](../plan.md)

## Design

| Component | Configuration | ADR |
|---|---|---|
| README §3, new phase 07 row, "Phase" column | "**Spark job definition:** one Python helper defines every Spark job, for Airflow and for manual runs" | [D-101](../../../docs/decisions/101-spark-job-definition.md) |
| README §3, new phase 07 row, "Initial idea of steps" column | "Spark job helper and DAGs; documents, end to end" | [D-101](../../../docs/decisions/101-spark-job-definition.md), [D-102](../../../docs/decisions/102-manual-spark-runs.md) |
| Home How to Run, "1. Phases" | New row for phase 07: status "In progress (07.01 done)", links to Run and Verify | — |
| Phase 07 Run page | Created from the template; nothing to run yet | — |
| Phase 07 Verify page | Created from the template; the 07.01 section says it has no manual check | — |

## Files

| File | Change |
|---|---|
| `README.md` | Modify: §3, new phase 07 row |
| `HOW_TO_RUN.md` | Modify: "1. Phases", new phase 07 row |
| `specs/07-spark-job-definition/HOW_TO_RUN.md` | Create: Run page from the template |
| `specs/07-spark-job-definition/README.md` | Create: Verify page from the template |
| `specs/07-spark-job-definition/plan.md` | Modify: step status |

## Verification Plan

No manual check: by the user's decision, every check of this phase is automated and run by the
agent, so this step skips the "at least one Manual check" rule.

| # | Type | Check | Command or Action | Expected Result | Result |
|---|---|---|---|---|---|
| 1 | Automated | Roadmap row added | `grep` the phase 07 row in `README.md` | The steps column lists the ideas of 07.02 and 07.03 | Pass: row at README.md line 41 lists both ideas |
| 2 | Automated | Phase pages linked | Check that the Run and Verify links in the home phase 07 row point to existing files | Both files exist | Pass: both files exist |
| 3 | Automated | Roadmap reads correctly | Compare the line numbers of the phase 06 and 07 rows in `README.md` and `HOW_TO_RUN.md`; resolve the links of the phase pages | The phase 07 row comes right after phase 06; every link resolves | Pass: README.md lines 40 and 41, HOW_TO_RUN.md lines 21 and 22; all links resolve |

## Teardown

No resource incurs cost.
