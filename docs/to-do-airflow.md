# To Do: Airflow (Phase 04)

Step 04.05 settles how Airflow reaches Airbyte. Step 04.04 has to be closed first: phase 04 runs in
order.

## 1. Where Phase 04 Stands

| Step | Status | Situation |
|---|---|---|
| [04.04 — Spark DAG](../specs/04-orchestration-airflow/04-spark-dag/spec.md) | **In progress** | Spec `Approved`; checks 4 to 9 still `Pending`. Check 7 refers to the manual run in phase 03 How to Run §6, written for the YAML that [D-101](decisions/101-spark-job-definition.md) removed. Phase 07 rewrote the DAG itself, so the spec is partly outdated |
| 04.05 — Airbyte DAG and end to end | To do | The [plan](../specs/04-orchestration-airflow/plan.md) says: "one DAG triggers the lab02 sync, then the dedup job; phase walkthrough". "How the Airbyte API credentials reach Airflow" was left to this step's spec |

## 2. Order

1. **Close 04.04:** `/sdd-implement 04.04`, to run the pending checks against today's DAG (built by
   the helper `spark_application.py`). Where the spec no longer matches, such as check 7, record the
   divergence with the user's approval.
2. **`/sdd-spec 04.05`:** it settles how the Airbyte credentials reach Airflow, and the DAG that runs
   the sync and then Spark.
   - **Credentials:** one option is a manual step, as in step 1 of the lab
     [One DAG for Airbyte and Spark](labs/airflow-airbyte-spark.md). Another is to give Airflow the
     connection through the chart, the same way as `AIRFLOW_CONN_KUBERNETES_DEFAULT`: an environment
     variable `AIRFLOW_CONN_AIRBYTE` read from a Kubernetes Secret in namespace `airflow`, created
     from `airbyte-auth-secrets` during bring-up.
   - **DAG:** the lab's DAG (`airbyte_spark.py`) already runs the sync and then Spark; 04.05's plan
     says "the dedup job" where the lab runs `create_objects.py`.
3. **Then the lab:** step 1 of [One DAG for Airbyte and Spark](labs/airflow-airbyte-spark.md) is
   simplified or removed, depending on 04.05's decision.
