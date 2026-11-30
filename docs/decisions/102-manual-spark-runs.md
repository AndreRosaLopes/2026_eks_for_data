# D-102 — Manual Spark Runs

Status: Accepted
Date: 2026-11-30
Phase: specs/07-spark-job-definition

## Context

With [D-101](101-spark-job-definition.md) there is no `SparkApplication` YAML left for
`kubectl apply`, the way labs start a single job today
([D-057](057-spark-job-run-start.md); `docs/labs/lab_create_objects_in_polaris.md` step 5). A manual
run still needs to start one script with its arguments (such as the catalog `prod`).

## Alternatives

| Alternative | Best Practices | Simplicity | Cost | Consistency with the Whole |
|---|---|---|---|---|
| A. A generic DAG `spark_run` with parameters `script` and `args`, triggered in the Airflow UI or with `airflow dags trigger` | Common: runs go through the orchestrator, with parameters | One DAG for every script | None | Airflow is up after every `up.sh`; run history, log and status in Airflow; `args` must arrive as a list (`render_template_as_native_obj=True`, not verified) |
| B. One DAG per job, each with its fixed parameters | Common: one DAG per pipeline | One more DAG file per job | None | Same as A |
| C. The helper, run from Git Bash, prints the `SparkApplication` as JSON for `kubectl apply` | Not common: a second way to start the same job | No new DAG; needs local Python and a helper that runs without Airflow installed | None | Keeps D-057 |

## Decision

- **Recommended:** A, because one file serves every script and a manual run follows the same path as
  a scheduled one.
- **Chosen:** A + C
- **Reason:** differs from the recommendation. Airflow stays the main path for runs, and
  `kubectl apply` of the helper's output stays for the labs and for testing the Spark Operator
  directly. D-057 therefore stays valid. The helper imports Airflow only when it builds a task, so
  printing the JSON needs only the Python standard library (Python 3.13.7 on the user's PC).

## Sources

- `airflow/providers/cncf/kubernetes/operators/spark_kubernetes.py`, provider
  `apache-airflow-providers-cncf-kubernetes` 10.25.0, read in the cluster's Airflow scheduler pod
- [Kubeflow Spark Operator: Getting Started (`kubectl apply`)](https://spark.kubeflow.org/en/latest/getting-started/)
