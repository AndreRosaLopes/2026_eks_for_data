"""Runs any script in pipelines/spark by hand (D-102): trigger it with the script and its arguments."""
from datetime import datetime

from airflow.sdk import Param, dag
from spark_application import spark_application


@dag(
    schedule=None,
    start_date=datetime(2026, 1, 1),
    catchup=False,
    # args reaches the SparkApplication as a list, not as text
    render_template_as_native_obj=True,
    params={
        "script": Param(type="string", description="Script in pipelines/spark, e.g. create_objects.py"),
        "args": Param([], type="array", description="Arguments passed to the script, one per line"),
    },
    tags=["spark"],
)
def spark_run():
    spark_application("{{ params.script }}", "{{ params.args }}", name="spark-run", task_id="run")


spark_run()
