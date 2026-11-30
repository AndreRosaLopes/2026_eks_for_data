# Spark Code Delivery: Where `kustomization.yaml` Lives and How Companies Deliver the Code

## 1. Where `kustomization.yaml` Lives

Its location is correct for the current approach. Kustomize, by default, only reads files inside or
below the folder where `kustomization.yaml` sits (not verified in the Kustomize docs). Since it
generates ConfigMap `spark-jobs` from the `.py` files in `pipelines/spark`, it has to stay in that
folder.

## 2. How the Code Reaches the Driver

The bigger question is whether to deliver the code through a ConfigMap at all.
[D-048](decisions/048-spark-job-code-delivery.md) chose a ConfigMap over S3 and over a baked image.
What the sources show:

| Way to deliver the code | In the sources |
|---|---|
| **Baked into the image** (`local:///app/job.py`) | The pattern shown in the Spark docs and in most examples. The code and its dependencies are versioned together, and the deployment is immutable |
| **S3** (`s3a://…/job.py`) | Documented by the Spark Operator and common on EMR. Needs the S3A connector in the image, which this project already has |
| **ConfigMap** (today, D-048) | No source found recommending it for Spark code. It works, but it is limited to 1 MiB and is uncommon in production |

## 3. The Usual Company Setup

An assessment from the sources above, not a documented standard:

- Spark code lives in its own folder.
- A CI pipeline builds a **job image** from it, for example `FROM` the platform Spark image +
  `COPY *.py`.
- The `SparkApplication` points to `local:///app/<script>.py`.
- Airflow triggers it through `SparkKubernetesOperator`.

This keeps the code apart from the platform image, which was the reason D-048 rejected baking the
code in. It also removes the ConfigMap and `kustomization.yaml` from `pipelines/spark`.

The cost is a CI build of a few minutes on every code change. Today, a push takes effect in about
3 minutes with no build.

Revisiting D-048 is a decision of its own, separate from D-073.

## Sources

- [Apache Spark — Running Spark on Kubernetes](https://spark.apache.org/docs/latest/running-on-kubernetes)
- [Apache Spark 3.0.3 — Running Spark on Kubernetes](https://spark.apache.org/docs/3.0.3/running-on-kubernetes.html)
- [CNCF — Spark Operator and S3 (Mastercard)](https://www.cncf.io/blog/2021/01/20/spark-operator-and-s3-4-integration-steps-to-operator-flames/)
- [HPE Ezmeral — Sample Spark Applications](https://docs.ezmeral.hpe.com/runtime-enterprise/56/reference/kubernetes-applications/spark/Sample_Spark_Applications.html)
- [spark-on-k8s-operator — user guide](https://github.com/GoogleCloudPlatform/spark-on-k8s-operator/blob/v1beta1-2.4.x/docs/user-guide.md)
- [spark-on-k8s-operator — issue 996 (S3A class not found)](https://github.com/GoogleCloudPlatform/spark-on-k8s-operator/issues/996)
- [pyspark-k8s-boilerplate (code in the image)](https://github.com/rodalbuyeh/pyspark-k8s-boilerplate)
- [Medium — Spark on Kubernetes](https://medium.com/@erkansirin/spark-on-kubernetes-cdeee9462315)
