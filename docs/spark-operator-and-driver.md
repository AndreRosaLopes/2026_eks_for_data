# Spark Operator and the Driver

## 1. Spark Operator

A **Kubernetes controller**: a program always running in the cluster (pod
`spark-operator-controller`, namespace `spark-operator`). It watches objects of type
**SparkApplication** and turns each one into a running Spark job. It runs no Spark code, and it
processes no data.

## 2. Its Relationship with the Driver

The operator **creates the driver and then watches it**. It does not create the executors.

```
SparkApplication (YAML/JSON: script, args, image, executors…)
        │ 1. watched by
        ▼
Spark Operator controller ── 2. runs spark-submit (a short JVM inside the controller pod)
        │
        │ 3. spark-submit asks Kubernetes for ONE pod
        ▼
Driver pod  (create-objects-driver)
        │ 4. runs your script (create_objects.py), plans the work
        │ 5. asks Kubernetes for the executor pods
        ▼
Executor pods ── run the tasks the driver hands them

Spark Operator ◄── 6. watches the driver pod's phase and writes it into the
                      SparkApplication .status: SUBMITTED → RUNNING → COMPLETED / FAILED
```

| | Spark Operator | Driver |
|---|---|---|
| What it is | A permanent Kubernetes controller | The main process of **one** Spark job |
| Lifetime | Always on | Only while its job runs |
| Creates | The driver (through `spark-submit`) | The executors |
| Runs your code | No | Yes: `main()` of the script |
| Knows about the data | No | Yes: it plans the stages and tasks |
| Reports to | The SparkApplication's `.status` | The operator, through its pod's state |

## 3. Why Their Memory Is Sized Apart

- **The operator** needs memory for `spark-submit`, which runs inside the controller pod, briefly,
  once per job. Several jobs submitted at the same moment run several `spark-submit` at once
  ([07.02 notes](../specs/07-spark-job-definition/02-helper-and-dags/spec.md#notes)).
- **The driver** needs the memory of the job itself, set in the SparkApplication (1 core and 1g
  per pod by default).
