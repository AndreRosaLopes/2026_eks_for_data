"""Bronze, then the silver objects: the Airbyte sync of lab 2.04, then create_objects.py."""
from datetime import datetime

from airflow.providers.airbyte.operators.airbyte import AirbyteTriggerSyncOperator
from airflow.sdk import Param, dag
from spark_application import spark_application


@dag(
    schedule=None,
    start_date=datetime(2026, 1, 1),
    catchup=False,
    params={
        "airbyte_connection_id": Param(type="string", description="Airbyte connection of lab 2.04"),
        "catalog": Param("prod", type="string", description="Polaris catalog"),
    },
    tags=["airbyte", "spark"],
)
def airbyte_spark():
    sync = AirbyteTriggerSyncOperator(
        task_id="airbyte_sync",
        airbyte_conn_id="airbyte",
        connection_id="{{ params.airbyte_connection_id }}",
        deferrable=True,
    )
    create_tables = spark_application("create_objects.py", ["{{ params.catalog }}"], executors=1)

    sync >> create_tables


airbyte_spark()