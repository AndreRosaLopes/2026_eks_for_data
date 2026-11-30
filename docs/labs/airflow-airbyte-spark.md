[Labs](README.md) › Airflow, Airbyte and Spark

# Lab — One DAG for Airbyte and Spark

## Goal

Write an Airflow DAG with two tasks in order: the Airbyte sync of
[lab 2.04](lab_ingestion_2.04.md), which brings the day's changes into bronze, then the Spark job
`create_objects.py`, which creates the silver schema and tables in Polaris
([Create the Silver Objects in Polaris](lab_create_objects_in_polaris.md)). One click in Airflow
runs both, and the second starts only if the first succeeds.

## Prerequisites

1. [Lab 2.04 — Date Cursor Ingestion with Airbyte](lab_ingestion_2.04.md) done: the connection
   `Postgres oltp (cursor) → S3 bronze oltp_cursor` exists in Airbyte.
2. [Lab — Create the Silver Objects in Polaris](lab_create_objects_in_polaris.md) done:
   `create_objects.py` and `create_objects.sql` are in ConfigMap `spark-jobs`, and catalog `prod`
   exists with Secret `polaris-credentials` in `spark`.
3. Airflow, Airbyte and the Spark Operator running, from the repository root in Git Bash:

   ```bash
   kubectl -n argocd get applications airflow airbyte spark-operator spark-jobs
   ```

   Expected: all four `Synced` and `Healthy`.

4. Git Bash in the repository root, with push access to `main`.

## Open the UIs

Each port-forward keeps its terminal busy: run each one in its own Git Bash terminal and keep it
open for the whole lab (Ctrl+C closes it).

**Airflow UI:**

```bash
kubectl -n airflow port-forward svc/airflow-api-server 8080:8080
```

Open `http://localhost:8080` and sign in as `admin`, with the password `AIRFLOW_ADMIN_PASSWORD` from
`.env`, or read it from the cluster:

```bash
kubectl -n airflow get secret airflow-admin -o jsonpath='{.data.password}' | base64 -d; echo
```

**Airbyte UI:**

```bash
kubectl -n airbyte port-forward svc/airbyte-airbyte-server-svc 8001:8001
```

Open `http://localhost:8001`, enter your email, and sign in with the password this command prints:

```bash
kubectl -n airbyte get secret airbyte-auth-secrets -o jsonpath='{.data.instance-admin-password}' | base64 -d; echo
```

The same access for every service: [How to Run, 4. Access](../../HOW_TO_RUN.md#4-access).

## Concepts

- **DAG, task, dependency:** a DAG (directed acyclic graph) is a workflow; each task is one step;
  `a >> b` makes `b` wait for `a` to succeed. If `a` fails, `b` is not run.
- **Airflow connection:** a named set of settings Airflow uses to reach another system (address,
  login, secret). It is stored in Airflow's metadata database, with the secret encrypted by the
  Fernet key ([D-065](../decisions/065-airflow-metadata-database.md)), so it never goes into Git.
  The DAG refers to it by name (`airbyte`).
- **Airbyte application credentials:** the Airbyte API (address
  `http://airbyte-airbyte-server-svc.airbyte:8001/api/public/v1`, inside the cluster) does not take
  the UI password. It takes a client ID and a client secret, which it exchanges for a short-lived
  token. Airbyte creates one pair for its instance admin, kept in Secret `airbyte-auth-secrets`;
  more pairs can be created in the Airbyte UI under **Settings** → **Applications**.
- **`AirbyteTriggerSyncOperator`:** the task that starts a sync of one Airbyte connection (by its
  ID) and waits for it to end. It comes from the Airbyte provider installed in the Airflow image
  ([D-066](../decisions/066-airbyte-provider-installation.md)).
- **Deferrable:** a task that mostly waits can hand the wait to Airflow's triggerer and free its
  pod ([D-074](../decisions/074-spark-task-deferrable.md)). Both tasks here wait: the sync for
  minutes, the Spark job for about 2 minutes.
- **The Spark task:** built by the helper
  [`spark_application.py`](../../pipelines/airflow/dags/spark_application.py)
  ([D-101](../decisions/101-spark-job-definition.md)) from a script name and its arguments, the same
  way as DAG `spark_run`.
- **Safe to run again:** the sync appends only rows changed since its cursor, and
  `create_objects.py` uses `IF NOT EXISTS`, so a second run of the DAG changes nothing that already
  exists.

## Steps

### 1. Give Airflow the Airbyte Credentials

Read the instance admin's client ID and secret from Airbyte's Secret:

```bash
kubectl -n airbyte get secret airbyte-auth-secrets -o jsonpath='{.data.instance-admin-client-id}' | base64 -d; echo
```

```bash
kubectl -n airbyte get secret airbyte-auth-secrets -o jsonpath='{.data.instance-admin-client-secret}' | base64 -d; echo
```

Create the connection in the Airflow UI:

1. Go to **Admin** → **Connections** and click **Add Connection**.
2. Fill in the fields below; leave every other field empty.

   | Field | Value | Why |
   |---|---|---|
   | Connection ID | `airbyte` | The name the DAG uses |
   | Connection Type | `Airbyte` | Shows the Airbyte provider's fields |
   | Server URL | `http://airbyte-airbyte-server-svc.airbyte:8001/api/public/v1` | Airbyte's public API, through its Service inside the cluster |
   | Client ID (optional) | The first output above | Identifies the application |
   | Client Secret (optional) | The second output above | Proves it; stored encrypted |
   | Token URL | Empty | The provider's default reaches `/api/public/v1/applications/token` on this host |

3. Click **Save**. Expected: `airbyte` appears in the **Connections** list, with type `airbyte`.

The secret goes into Airflow's encrypted store, never into a file or Git.

**Testing the connection:** the **Test** button is disabled, because Airflow ships with connection
testing turned off (setting `[core] test_connection`, default `Disabled`). Even when enabled, the
Airbyte test only calls Airbyte's health check, which does not check the client ID and secret. The
real test is the first run in [5](#5-follow-the-run): if a value is wrong, `airbyte_sync` fails at
once with an authentication error in its log; fix the connection (**Edit** in the list) and run the
DAG again.

### 2. Find the Airbyte Connection ID

In the [Airbyte UI](#open-the-uis), open the connection
`Postgres oltp (cursor) → S3 bronze oltp_cursor`. Its ID is the last part of the page address,
after `/connections/`, such as `3e5b2863-3a28-4cfe-9098-39e7959032d3`. Keep it for
[4](#4-run-the-dag).

### 3. Write the DAG

Create `pipelines/airflow/dags/airbyte_spark.py`:

```python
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
```

| Line | Why |
|---|---|
| `schedule=None` | Runs only when triggered |
| `params` | Asked for at each run; `catalog` defaults to `prod` |
| `airbyte_conn_id="airbyte"` | The Airflow connection of [1](#1-give-airflow-the-airbyte-credentials) |
| `connection_id="{{ params.airbyte_connection_id }}"` | The Airbyte connection to sync, filled in at run time |
| `deferrable=True` | The wait for the sync moves to the triggerer; no pod waits |
| `spark_application("create_objects.py", …, executors=1)` | The Spark task: the script, the catalog, one executor (DDL runs on the driver) |
| `sync >> create_tables` | The Spark task waits for the sync to succeed |

Commit and push:

```bash
git add pipelines/airflow/dags/airbyte_spark.py
git commit -m "Add DAG that syncs bronze with Airbyte, then creates the silver objects"
git push
```

Airflow reads the DAGs from `main` ([D-067](../decisions/067-dag-delivery.md)). Within a few
minutes, `airbyte_spark` appears in the Airflow UI under **Dags**, paused.

### 4. Run the DAG

In the Airflow UI, open `airbyte_spark` and click **Trigger**. Fill in the form as below, then
click **Trigger** at the bottom of the form.

| Field | What it is | Fill in |
|---|---|---|
| **Single Run** / **Backfill** | Single Run creates one run; Backfill creates one run per date of a past range, for scheduled DAGs | **Single Run** |
| **Logical Date** | The date the run stands for; scheduled DAGs use it to pick the period of data to process | Keep as it is: this DAG does not use it |
| **Dag is paused** (shown only while the DAG is paused) | **Unpause:** the DAG is switched on and the run starts now. **Drain:** the run goes ahead, then the DAG pauses again. **Keep paused:** the run waits until the DAG is switched on | **Unpause**: the DAG has no schedule, so being on never starts a run by itself |
| **airbyte_connection_id** | This DAG's parameter: the Airbyte connection to sync | The ID of [2](#2-find-the-airbyte-connection-id) |
| **catalog** | This DAG's parameter: the Polaris catalog where `create_objects.py` creates the objects | `prod` (the default) |
| **Run ID** | The run's name in Airflow; generated if left empty | Empty |
| **Dag Run Note** | Free text saved with the run | Empty, or a note such as `lab test` |

### 5. Follow the Run

In the Airflow UI, open the run in **Grid** view: `airbyte_sync` turns green first, then
`create_objects` starts. While the sync runs, its job appears in the Airbyte UI on the connection's
**Timeline**. While the Spark task runs, watch its pods:

```bash
kubectl -n spark get pods -w
```

Expected: a driver pod `create-objects-<suffix>-driver` (Airflow adds a random suffix to each run's
name), then its executor, both ending `Completed`. Ctrl+C to stop watching.

## Validation

1. The run: in the Airflow UI, both tasks green and the run `success`.
2. The sync: in the Airbyte UI, the connection's **Timeline** shows a new successful sync at the run
   time, with the number of records it moved.
3. The Spark task: open `create_objects` → **Logs** in the Airflow UI. Expected: 9 `done:` lines
   and 8 `object silver.<table>` lines, as in
   [the create-objects lab, Validation 1](lab_create_objects_in_polaris.md#validation).
4. The order: in the **Grid** view, `create_objects` started after `airbyte_sync` ended.

## Questions

1. What happens to `create_objects` if the sync fails, and why?
2. Why does the DAG keep the Airbyte credentials out of the DAG file?
3. Why can the DAG run twice in a row without harm?
4. What would change in the DAG to run every day at 06:00?

## Cleanup

Keep the DAG and the connection: later labs reuse them. To remove them, delete
`pipelines/airflow/dags/airbyte_spark.py` and push, then delete the connection `airbyte` in the
Airflow UI under **Admin** → **Connections**.
