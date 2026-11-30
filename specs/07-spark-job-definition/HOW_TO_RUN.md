[How to Run](../../HOW_TO_RUN.md) › 07 — Spark job definition: **Run** | [Verify](README.md)

# 07 — Spark Job Definition: How to Run

What to execute in this phase, once the environment is up. The checks and expected results are in
[Verify](README.md).

## Prerequisites

- The environment up: [How to Run, 3.1 Bring Up](../../HOW_TO_RUN.md#31-bring-up); Argo CD shows the
  phase services **Synced** and **Healthy**.

## 1. Run a Spark Script Through Airflow

DAG `spark_run` runs any script in `pipelines/spark` with its arguments
([D-102](../../docs/decisions/102-manual-spark-runs.md)). In the Airflow UI, **Trigger** `spark_run`
and fill in `script` and `args` (one argument per line), or from Git Bash (example: the silver
objects in catalog `prod`):

```bash
kubectl -n airflow exec deploy/airflow-scheduler -c scheduler -- airflow dags trigger spark_run --conf '{"script": "create_objects.py", "args": ["prod"]}'
```

A run takes about 2 minutes. Trigger runs one at a time: several submissions at the same moment can
exceed the Spark Operator controller's memory ([07.02 notes](02-helper-and-dags/spec.md#notes)).

## 2. Run a Spark Script With kubectl

The helper prints the same `SparkApplication` as JSON for `kubectl apply`. Delete the previous run
first: a manual run keeps the same name. Example: `create_objects.py` in catalog `prod`, with one
executor:

```bash
kubectl -n spark delete sparkapplication create-objects --ignore-not-found
python pipelines/airflow/dags/spark_application.py create_objects.py prod --executors 1 | kubectl apply -f -
kubectl -n spark get sparkapplication create-objects -w
```

Read the result in the driver log:

```bash
kubectl -n spark logs create-objects-driver
```
