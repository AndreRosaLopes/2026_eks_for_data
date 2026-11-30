# 07 — Spark Job Definition: Plan

Status: Approved

## Objective

Every Spark job is defined in one place: a Python helper that builds the `SparkApplication`. Airflow
tasks name the script they run (`spark_application("<script>.py", [args])`), a generic DAG runs any
script by hand, and the same helper prints the `SparkApplication` for `kubectl apply`. A new job is a
`.py` file and its line in `kustomization.yaml`.

## Scope

- Helper `pipelines/airflow/dags/spark_application.py`: builds the `SparkApplication` once (image,
  S3A, Polaris catalog `lake`, ConfigMap `spark-jobs`, `polaris-credentials`, Karpenter annotations,
  executors with default 2); returns a `SparkKubernetesOperator` (`template_spec`, deferrable); run
  from Git Bash, prints the `SparkApplication` as JSON for `kubectl apply`
- Generic DAG `spark_run`: parameters `script` and `args`
- DAG `spark_dedup_orders` rewritten with the helper
- `create-objects.yaml`, `dedup-orders.yaml` and `read-bronze-orders.yaml` removed
- The divergent documents updated: phase 03 How to Run, `docs/labs/lab_create_objects_in_polaris.md`
  steps 3 and 5, `docs/labs/lab_transformation_3.01.md`, `docs/spark-jobs-configmap.md`,
  `docs/kustomization.md`, README §3
- Every verification is automated and run by Claude

## Out of Scope

- Script names and format (development work)
- How the code reaches the driver ([D-048](../../docs/decisions/048-spark-job-code-delivery.md); see
  `docs/spark-code-delivery.md`)
- Spark driver and executor CPU and memory (phase 06)
- A Jupyter environment
- Azure and GCP deployments

## Done When

- `pipelines/spark` holds only scripts, the SQL file and `kustomization.yaml`: no `SparkApplication`
  YAML
- Each of the three scripts ends `COMPLETED` when run through DAG `spark_run`
- Each of the three scripts ends `COMPLETED` when run with the helper's output piped to
  `kubectl apply`
- DAG `spark_dedup_orders` ends `success`, and its task names `dedup_orders.py`
- No document refers to the removed YAML files
- Every check above is automated and run by Claude

## Decisions

- [D-101 — Spark Job Definition](../../docs/decisions/101-spark-job-definition.md) (supersedes D-073)
- [D-102 — Manual Spark Runs](../../docs/decisions/102-manual-spark-runs.md)

## Steps

| # | Step | Status |
|---|---|---|
| 07.01 | [Roadmap](01-roadmap/spec.md): README §3, the phase 07 row | Done |
| 07.02 | [Helper and DAGs](02-helper-and-dags/spec.md): `spark_application.py`, DAG `spark_run`, DAG `spark_dedup_orders` rewritten, the three YAMLs removed; each script runs through Airflow and through `kubectl apply` | In progress |
| 07.03 | [Documents, end to end](03-documents/spec.md): How to Run, labs and docs updated; the "Done When" checks on a full run | To do |
