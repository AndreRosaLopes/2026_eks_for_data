# 07.03 — Documents, End to End: Specification

Status: Implemented
Phase: [07 — Spark Job Definition](../plan.md)

## Design

| Component | Configuration | ADR |
|---|---|---|
| Lab "Create the Silver Objects in Polaris", step 3 | Replaced: no `SparkApplication` file to write; the job is defined by the helper | [D-101](../../../docs/decisions/101-spark-job-definition.md) |
| Lab "Create the Silver Objects in Polaris", step 4 | The `git add` of `create-objects.yaml` removed | D-101 |
| Lab "Create the Silver Objects in Polaris", step 5 | Run with the helper's output to `kubectl apply`, plus the `spark_run` alternative | [D-102](../../../docs/decisions/102-manual-spark-runs.md) |
| Lab "Create the Silver Objects in Polaris", Concepts | "How the script reaches the pod" and "Spark Operator" name the helper instead of the YAML | D-101 |
| Lab 3.01, sections 2 and 3 | No `bronze-to-silver-<variant>.yaml`; each variant runs its script through the helper, with `kubectl apply` | D-101, D-102 |
| Phase 03 How to Run, bronze read and dedup runs | Run through the helper, linking to [phase 07 Run](../HOW_TO_RUN.md) | D-101, D-102 |
| `docs/spark-jobs-configmap.md` | The script still arrives through the ConfigMap; the job definition comes from the helper | D-101 |
| `docs/kustomization.md`, diagram and text | The YAML path replaced by the helper path | D-101 |
| `evolutions_01.md`, "How Spark Already Works" | The job template row names the helper and D-101 | D-101 |
| History left unchanged | D-073, the step specs of phases 03 and 04 | — |
| End-to-end test | One job only: `create_objects.py`, run once with the lab's own step 5 command | User's decision |
| Airflow path | Not run again: 07.02 recorded `create_objects.py` ending `success` through `spark_run` | User's decision |
| Plan "Done When" | Rewritten for one script (`create_objects.py`) instead of each of the three and DAG `spark_dedup_orders` | User's decision |

## Files

| File | Change |
|---|---|
| `docs/labs/lab_create_objects_in_polaris.md` | Modify: Concepts, steps 3, 4 and 5 |
| `docs/labs/lab_transformation_3.01.md` | Modify: sections 2 and 3, and the cleanup |
| `specs/03-processing-spark-iceberg/HOW_TO_RUN.md` | Modify: the bronze read and dedup runs |
| `docs/spark-jobs-configmap.md` | Modify: where the job definition comes from |
| `docs/kustomization.md` | Modify: diagram and text |
| `evolutions_01.md` | Modify: the job template row |
| `specs/07-spark-job-definition/README.md` | Modify: 07.03 section and the end-to-end verification |
| `HOW_TO_RUN.md` | Modify: phase 07 status |
| `specs/07-spark-job-definition/plan.md` | Modify: "Done When" for one script; step and phase status |

## Verification Plan

No manual check: by the user's decision, every check of this phase is automated and run by the
agent, so this step skips the "at least one Manual check" rule. By the user's decision, the
end-to-end test runs one job only.

| # | Type | Check | Command or Action | Expected Result | Result |
|---|---|---|---|---|---|
| 1 | Automated | No `SparkApplication` YAML | List `pipelines/spark` | Only scripts, the SQL file and `kustomization.yaml` | Pass: `create_objects.py`, `create_objects.sql`, `dedup_orders.py`, `kustomization.yaml`, `read_bronze_orders.py` |
| 2 | Automated | One job through `kubectl apply`, as the lab says | Run step 5 of the create-objects lab as written | `COMPLETED`; 9 `done:` lines | Pass: `COMPLETED`; 9 `done:` lines |
| 3 | Automated | The same job through Airflow | Read the 07.02 run `seq-create-objects` of `spark_run` | `success` | Pass: `success`, with `args` `["prod"]` and `script` `create_objects.py` |
| 4 | Automated | No document refers to the removed YAMLs | `git grep` the three YAML names, excluding D-073 and the step specs of phases 03 and 04 | No match | Pass: only [D-101](../../../docs/decisions/101-spark-job-definition.md)'s Context, which records the state it replaced, as D-073 does |

### Notes

- **Labs left to the user:** labs 3.01 A, B and C and 3.02 still have a "Write the
  `SparkApplication`" step that creates its own YAML (`bronze-to-silver-<variant>.yaml`,
  `silver-to-gold.yaml`), and 3.02 runs it with `sed`. Those files never existed, so check 4 does not
  match them, but the steps contradict D-101. By the user's decision, the user updates these labs
  by hand.

## Teardown

Delete the `create-objects` `SparkApplication` that check 2 creates in namespace `spark`.
