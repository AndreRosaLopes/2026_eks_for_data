# D-101 — Spark Job Definition

Status: Accepted
Date: 2026-11-30
Phase: specs/07-spark-job-definition

## Context

Each Spark script has its own `SparkApplication` YAML in `pipelines/spark/` (`create-objects.yaml`,
`dedup-orders.yaml`, `read-bronze-orders.yaml`), and the Airflow DAG points `application_file` at it
([D-073](073-spark-dag-job-definition.md)). About 80% of each file is identical (image, S3A and
Polaris settings, ConfigMap volume, `polaris-credentials`, Karpenter annotations); only the name, the
script, the arguments and the executor count differ. The goal is an Airflow task that names the
script it runs, with the shared settings written once.

`SparkKubernetesOperator` 10.25.0 (the installed provider) accepts the `SparkApplication` either as a
YAML file (`application_file`) or as a Python dictionary (`template_spec`); it wraps a dictionary
without a `spark` key as `{"spark": body}`, renders `template_spec` as a template, and adds a random
suffix to the name by default (`random_name_suffix=True`), so runs never collide. Read in the
operator's source in the cluster.

## Alternatives

| Alternative | Best Practices | Simplicity | Cost | Consistency with the Whole |
|---|---|---|---|---|
| A. One YAML template (`<name>`, `<script>`, `<args>`) plus a Python helper that fills it and passes `template_spec`; manual runs fill it with `sed` | Documented operator form | One YAML and a helper; the task names the `.py` | None | Shared settings once (AGENTS.md §1.8); keeps manual `kubectl apply` ([D-057](057-spark-job-run-start.md)); the helper import from the DAG folder is not confirmed |
| B. One YAML per job (today, D-073) | Documented operator form | One file per job with repeated content; the task names the YAML | None | Shared settings copied in every file (against AGENTS.md §1.8) |
| C. Python only: a helper builds the whole `SparkApplication` as a dictionary and passes `template_spec`; no YAML | Documented operator form; teams with many jobs usually generate it from a Python function (community examples, no official source) | One Python file; the task names the `.py` | None | Shared settings once; no YAML for manual `kubectl apply` (see [D-102](102-manual-spark-runs.md)); the helper import is not confirmed |
| D. One YAML template with Airflow placeholders (`{{ params.script }}`), `application_file` and per-task `params`; no helper | Documented operator form | One YAML, no helper; manual `sed` must replace `{{ params.script }}` | None | Shared settings once; manual `kubectl apply` possible but awkward |

## Decision

- **Recommended:** C, because it is the simplest (one file), matches how teams generate Spark jobs
  from Python, and keeps the job definition in one place; the four forms tie on best practices.
- **Chosen:** C
- **Reason:** follows the recommendation. It supersedes D-073. The executor count becomes a helper
  parameter with default 2, the value the jobs already use; `create_objects.py` passes 1, as today.

## Sources

- `airflow/providers/cncf/kubernetes/operators/spark_kubernetes.py`, provider
  `apache-airflow-providers-cncf-kubernetes` 10.25.0, read in the cluster's Airflow scheduler pod
- [Airflow — Dag Bundles](https://airflow.apache.org/docs/apache-airflow/3.2.2/administration-and-deployment/dag-bundles.html)
- Non-official: [Airflow discussion #61901 — `subdir` on `sys.path`](https://github.com/apache/airflow/discussions/61901)
