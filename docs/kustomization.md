# `kustomization.yaml`

## 1. Definition

The input file of **Kustomize**, a tool built into `kubectl` (`kubectl apply -k`). It generates or
customizes Kubernetes manifests declaratively, with no templates, and outputs plain YAML.

## 2. What It Is For

- Listing the resources to apply (`resources:`)
- Applying common changes to them: namespace, labels, image tags, patches per environment
- **Generating** ConfigMaps and Secrets from files (`configMapGenerator`, `secretGenerator`)

## 3. What It Does in `pipelines/spark/kustomization.yaml`

| Line | Effect |
|---|---|
| `namespace: spark` | Creates the ConfigMap in namespace `spark` |
| `configMapGenerator` → `name: spark-jobs` | Generates a ConfigMap called `spark-jobs` |
| `files:` (4 files) | Each file becomes one key in the ConfigMap, with the file's content as its value |
| `disableNameSuffixHash: true` | Keeps the name exactly `spark-jobs`. Without it, Kustomize appends a content hash (`spark-jobs-7h2k9…`) and the `SparkApplication` can't find it |

**Who runs it:** Argo CD. The Argo CD application `spark-jobs` points to `pipelines/spark` on branch
`main` of `github.com/AndreRosaLopes/2026_eks_for_data`, with source type `Kustomize`. On every
sync, Argo CD runs Kustomize and applies the ConfigMap it generates.

## 4. Diagram

```
 YOUR PC                    GITHUB (main)                 EKS CLUSTER
 ───────                    ─────────────                 ───────────

 pipelines/spark/           pipelines/spark/              Argo CD (app "spark-jobs")
 ├ create_objects.py  git   ├ create_objects.py   sync    │ runs Kustomize on
 ├ create_objects.sql ────► ├ create_objects.sql ───────► │ kustomization.yaml
 ├ dedup_orders.py    push  ├ dedup_orders.py    (~3 min) │
 ├ read_bronze_...py        ├ read_bronze_...py           ▼
 └ kustomization.yaml       └ kustomization.yaml    ConfigMap "spark-jobs"  (namespace spark)
                                                    ├ create_objects.py
 pipelines/airflow/dags/                            ├ create_objects.sql
 └ spark_application.py  (the helper)               ├ dedup_orders.py
        │ prints the SparkApplication               └ read_bronze_orders.py
        │ | kubectl apply                                     ▲
        ▼                                                     │ configMap.name: spark-jobs
 SparkApplication "create-objects" ─────────────────────► volume "jobs"
 (sent straight from your PC, not via Git)                    │ volumeMounts.name: jobs
                                                              ▼
                                                     Driver pod
                                                     /opt/spark/jobs/
                                                     ├ create_objects.py  ◄─ mainApplicationFile
                                                     ├ create_objects.sql    local:///opt/spark/jobs/...
                                                     ├ dedup_orders.py
                                                     └ read_bronze_orders.py
```

The diagram shows two separate paths:

1. **The scripts go through Git:** `git push` → Argo CD runs Kustomize → the `spark-jobs` ConfigMap
   is updated.
2. **The job definition goes straight from your PC:** the helper `spark_application.py` prints the
   `SparkApplication` ([D-101](decisions/101-spark-job-definition.md)), and `kubectl apply` sends it
   to the cluster. From Airflow, the same helper creates it
   ([D-102](decisions/102-manual-spark-runs.md)). The Spark Operator reads it and creates the driver
   pod, which mounts the ConfigMap through the volume `jobs` at `/opt/spark/jobs`.
