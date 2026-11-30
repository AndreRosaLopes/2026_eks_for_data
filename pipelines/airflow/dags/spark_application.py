"""Defines every Spark job: one SparkApplication built from a script name and its arguments (D-101).

In a DAG, spark_application("<script>.py", [args]) returns the Airflow task that runs it.
From Git Bash, the same SparkApplication is printed as JSON for kubectl apply (D-102):

    python pipelines/airflow/dags/spark_application.py create_objects.py prod --executors 1 | kubectl apply -f -
"""
import argparse
import json

IMAGE = "ghcr.io/andrerosalopes/spark:4.0.5-iceberg1.12.0"
DO_NOT_DISRUPT = {"karpenter.sh/do-not-disrupt": "true"}  # never evicted by consolidation (D-075)

SPARK_CONF = {
    # Bronze through S3A with IRSA only (D-058)
    "spark.hadoop.fs.s3a.aws.credentials.provider":
        "software.amazon.awssdk.auth.credentials.WebIdentityTokenFileCredentialsProvider",
    "spark.hadoop.fs.s3a.endpoint.region": "us-east-1",
    # Polaris as the Iceberg REST catalog "lake" (D-044); warehouse and credential set by the script
    "spark.sql.extensions": "org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions",
    "spark.sql.catalog.lake": "org.apache.iceberg.spark.SparkCatalog",
    "spark.sql.catalog.lake.type": "rest",
    "spark.sql.catalog.lake.uri": "http://polaris.polaris.svc.cluster.local:8181/api/catalog",
    "spark.sql.catalog.lake.scope": "PRINCIPAL_ROLE:ALL",
    "spark.sql.catalog.lake.token-refresh-enabled": "true",
    "spark.sql.catalog.lake.client.region": "us-east-1",
    # Silver through credentials vended by Polaris (D-049)
    "spark.sql.catalog.lake.header.X-Iceberg-Access-Delegation": "vended-credentials",
    # Keeps the Polaris credential out of the Spark UI and logs
    "spark.redaction.regex": "(?i)secret|password|token|access[.]?key|credential",
}


def spark_application_spec(script, args=(), executors=2, name=None):
    """The SparkApplication that runs pipelines/spark/<script>, as a dictionary."""
    return {
        "apiVersion": "sparkoperator.k8s.io/v1beta2",
        "kind": "SparkApplication",
        "metadata": {
            "name": name or script.removesuffix(".py").replace("_", "-"),
            "namespace": "spark",
        },
        "spec": {
            "type": "Python",
            "mode": "cluster",
            "sparkVersion": "4.0.5",
            "image": IMAGE,
            # A rebuilt image keeps the same tag (D-054), so nodes must not reuse a cached copy
            "imagePullPolicy": "Always",
            # Script from ConfigMap spark-jobs (D-048)
            "mainApplicationFile": f"local:///opt/spark/jobs/{script}",
            # A list, or a template that renders to one (DAG spark_run)
            "arguments": args if isinstance(args, str) else list(args),
            "restartPolicy": {"type": "Never"},
            "sparkConf": SPARK_CONF,
            "volumes": [{"name": "jobs", "configMap": {"name": "spark-jobs"}}],
            # Spark defaults for cores and memory: 1 core and 1g per pod
            "driver": {
                "annotations": DO_NOT_DISRUPT,
                "serviceAccount": "spark",
                "volumeMounts": [{"name": "jobs", "mountPath": "/opt/spark/jobs"}],
                # Engines' principal (D-062), from Secret polaris-credentials (D-031)
                "envFrom": [{"secretRef": {"name": "polaris-credentials"}}],
            },
            "executor": {
                "instances": executors,
                "annotations": DO_NOT_DISRUPT,
                "serviceAccount": "spark",
            },
        },
    }


def spark_application(script, args=(), executors=2, name=None, task_id=None):
    """The Airflow task that creates the SparkApplication and waits for it without a pod (D-074)."""
    # Imported here, so printing the JSON from Git Bash needs no Airflow (D-102)
    from airflow.providers.cncf.kubernetes.operators.spark_kubernetes import SparkKubernetesOperator

    spec = spark_application_spec(script, args, executors, name)
    return SparkKubernetesOperator(
        task_id=task_id or spec["metadata"]["name"].replace("-", "_"),
        namespace="spark",
        template_spec=spec,
        deferrable=True,
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Print a Spark job's SparkApplication as JSON.")
    parser.add_argument("script", help="script in pipelines/spark, e.g. create_objects.py")
    parser.add_argument("args", nargs="*", help="arguments passed to the script")
    parser.add_argument("--executors", type=int, default=2, help="number of executors (default 2)")
    options = parser.parse_args()
    print(json.dumps(spark_application_spec(options.script, options.args, options.executors), indent=2))
