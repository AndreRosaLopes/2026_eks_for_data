# 07.02 — Helper and DAGs: Specification

Status: Approved
Phase: [07 — Spark Job Definition](../plan.md)

## Design

| Component | Configuration | ADR |
|---|---|---|
| Helper `spark_application.py` | Builds one `SparkApplication` from a script name, its arguments and an executor count (default 2) | [D-101](../../../docs/decisions/101-spark-job-definition.md) |
| Helper, shared settings | The settings of today's `dedup-orders.yaml`, written once: image, `imagePullPolicy: Always`, S3A with IRSA, Polaris catalog `lake`, ConfigMap `spark-jobs`, `polaris-credentials`, `karpenter.sh/do-not-disrupt` | D-054, D-058, D-044, D-049, D-062, D-075 |
| Helper, job name | Taken from the script name (`dedup_orders.py` → `dedup-orders`) | D-101 |
| Helper, in a DAG | Returns a `SparkKubernetesOperator`: namespace `spark`, `template_spec`, `deferrable=True` | D-101, D-074 |
| Helper, from Git Bash | Prints the `SparkApplication` as JSON for `kubectl apply`; uses only the Python standard library | [D-102](../../../docs/decisions/102-manual-spark-runs.md) |
| Helper, Airflow import | Done only when a task is built, so printing needs no Airflow | D-102 |
| DAG `spark_run` | Parameters `script` (text) and `args` (list); one task built by the helper | D-102 |
| DAG `spark_run`, argument type | `render_template_as_native_obj=True`, so `args` reaches the job as a list, not as text | D-102 |
| DAG `spark_dedup_orders` | Same parameters as today (catalog, namespace, table); its task built by the helper with `dedup_orders.py` | D-101 |
| `create_objects.py` runs | Executor count 1, as today | D-101 |
| Manual re-run | Same name on every run: delete the previous `SparkApplication` first, as today | D-057 |
| Airflow runs | A random suffix on every name (operator default), so runs never collide | D-101 |
| The three YAML files | Removed; `kustomization.yaml` unchanged (they were never in the ConfigMap) | D-101 |
| Test target of `dedup_orders.py` | Catalog `prod`, namespace `verify`, table `orders`: keeps the lab's `silver` tables untouched | — |

## Files

| File | Change |
|---|---|
| `pipelines/airflow/dags/spark_application.py` | Create: the helper |
| `pipelines/airflow/dags/spark_run.py` | Create: the generic DAG for manual runs |
| `pipelines/airflow/dags/spark_dedup_orders.py` | Modify: its task built by the helper |
| `pipelines/spark/create-objects.yaml` | Delete: replaced by the helper |
| `pipelines/spark/dedup-orders.yaml` | Delete: replaced by the helper |
| `pipelines/spark/read-bronze-orders.yaml` | Delete: replaced by the helper |
| `specs/07-spark-job-definition/HOW_TO_RUN.md` | Modify: run a script through `spark_run` and through `kubectl apply` |
| `specs/07-spark-job-definition/README.md` | Modify: the 07.02 section |
| `HOW_TO_RUN.md` | Modify: the phase 07 status |
| `specs/07-spark-job-definition/plan.md` | Modify: step status |

## Verification Plan

No manual check: by the user's decision, every check of this phase is automated and run by the
agent, so this step skips the "at least one Manual check" rule. The DAG checks need the changes on
branch `main`, because Airflow reads the DAGs from GitHub (D-067).

| # | Type | Check | Command or Action | Expected Result | Result |
|---|---|---|---|---|---|
| 1 | Automated | Helper prints a valid `SparkApplication` | Helper output for `create_objects.py prod` to `kubectl apply --dry-run=server` | Accepted by the cluster | Pending |
| 2 | Automated | Manual run: `read_bronze_orders.py` | Helper output to `kubectl apply`; watch the state | `COMPLETED` | Pending |
| 3 | Automated | Manual run: `create_objects.py` | Helper output (`prod`, 1 executor) to `kubectl apply` | `COMPLETED`; 9 `done:` lines in the driver log | Pending |
| 4 | Automated | Manual run: `dedup_orders.py` | Helper output (`prod verify orders`) to `kubectl apply` | `COMPLETED`; equal `rows` and `distinct_orderkey` in the driver log | Pending |
| 5 | Automated | Airflow imports the helper | `airflow dags list-import-errors` | No error; `spark_run` and `spark_dedup_orders` listed | Pending |
| 6 | Automated | `spark_run` runs each script | `airflow dags trigger spark_run` once per script, with its `script` and `args` | Three runs `success` | Pending |
| 7 | Automated | `args` arrives as a list | Read `spec.arguments` of a `SparkApplication` created by `spark_run` | A list of strings, such as `["prod"]` | Pending |
| 8 | Automated | `spark_dedup_orders` runs | `airflow dags trigger spark_dedup_orders` with `prod verify orders` | Run `success`; its `SparkApplication` names `dedup_orders.py` | Pending |
| 9 | Automated | No YAML left | List `pipelines/spark` | Only `.py`, `.sql` and `kustomization.yaml` | Pending |

## Teardown

Delete the `SparkApplication` objects the checks created in namespace `spark`. Table
`prod.verify.orders` stays: a few KB in the silver bucket.
