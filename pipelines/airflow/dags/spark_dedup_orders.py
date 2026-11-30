"""Runs the Spark dedup job (phase 03) from Airflow (step 04.04).

The SparkApplication is built by the helper (D-101) with this run's catalog, namespace and table;
Airflow creates it in namespace spark and waits for it without holding a pod (D-074).
"""
from datetime import datetime

from airflow.sdk import Param, dag
from spark_application import spark_application


@dag(
    schedule=None,
    start_date=datetime(2026, 1, 1),
    catchup=False,
    params={
        "catalog": Param(type="string", description="Polaris catalog, chosen in the lab"),
        "namespace": Param(type="string", description="Iceberg namespace"),
        "table": Param(type="string", description="Iceberg table"),
    },
    tags=["spark"],
)
def spark_dedup_orders():
    spark_application(
        "dedup_orders.py", ["{{ params.catalog }}", "{{ params.namespace }}", "{{ params.table }}"]
    )


spark_dedup_orders()
