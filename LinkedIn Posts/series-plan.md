# LinkedIn Series Plan with Interview Relevance

## 1. What Changed

- **Private repository:** posts no longer point to the repo or labs. Each post has to stand on its
  own, with a diagram, a code snippet, the decision and the trade-off. The repo stays the interview
  case study.
- **Velero is post 2:** right after the platform, as the cost story. A Kubernetes data platform
  can't stay on for a month of labs.
- **New interview column:** the vault's `Career/Jobs` folder has 346 job descriptions. The counts
  are how many mention each topic by keyword search, so they're approximate. Each post closes with
  the interview question it answers. People preparing for interviews save and share that kind of
  post, which brings connections without asking.
- **Spark merged:** the "jar version puzzle" post is now part of the Spark post, because it's rarely
  asked in interviews.

## 2. Posts

| # | Title | What it shows (repo source) | Interview topics (job descriptions mentioning it, of 346) and the question it answers |
|---|---|---|---|
| 1 | I built an open-source data platform on AWS: Airbyte, Spark, Iceberg, Airflow and Argo CD | Architecture image (`docs/image/`), why each component | Lakehouse (75), medallion bronze/silver/gold (54), AWS (127). *"Design a data platform end to end."* |
| 2 | A Kubernetes data platform can't run 24/7 for a lab: one command up, one down, Velero restores the data | `up.sh`/`down.sh`, backups of four databases, buckets that survive teardown (phase 05) | Cost optimization (10), Terraform/IaC (49), CI/CD (98). *"How do you keep cloud costs under control?"* |
| 3 | CDC from Postgres with Airbyte: why a timestamp cursor misses deletes, and the replication slot that can fill your disk | Cursor vs. CDC, WAL, publication, slot limit (labs 2.03 to 2.05, D-039 to D-041) | CDC (12), incremental load, Postgres (32). *"Implement incremental loads; how do you capture deletes?"* |
| 4 | Spark on Kubernetes: Spark Operator vs. spark-submit, the driver, and the jars that must match | Operator, driver and executors, code delivery, `hadoop-aws`/AWS SDK jars (D-045 to D-055) | Spark/PySpark (180), performance (57). *"What do the driver and executors do?"* |
| 5 | Bronze to silver with Spark and Iceberg: deduplicating a CDC stream | Dedup job, latest record per key (phase 03, lab 3.01) | Idempotency, MERGE/upsert, Delta/Iceberg (61/6). *"What happens if your job runs twice?"* |
| 6 | Iceberg with Apache Polaris: a self-hosted REST catalog, no Databricks or Snowflake | Catalog, namespaces, engine credentials (lab 3.00, D-044, D-059 to D-062) | Governance/catalog (99), lakehouse (75). *"Why a table format and a catalog instead of plain Parquet?"* |
| 7 | A star schema in Iceberg: surrogate keys when there's no identity column | Silver to gold (lab 3.02), `docs/iceberg-surrogate-keys.md` | Data modeling/star schema/SCD (95), SQL (289). *"Walk me through SCD Type 2 and surrogate keys."* |
| 8 | Airflow orchestrating Airbyte and Spark, with one Spark job definition for every run | DAGs from Git, deferrable tasks, job helper (phases 04 and 07) | Airflow (88), orchestration (78), Python (250). *"How do you orchestrate dependencies and retries?"* |
| 9 | Kubernetes requests and limits from measured memory, not guesses | Startup and work peaks, `scripts/measure-usage.sh` (phase 06) | Performance tuning (57), cost (10). *"How do you troubleshoot an out-of-memory failure?"* |
| 10 | 100+ architecture decisions with an AI agent: spec-driven development in practice | SDD skills, `docs/principles.md`, ADRs | AI/GenAI/LLM (102). *"How do you use AI in your engineering work?"* |
| 11 | Organizing Spark code like a Databricks Asset Bundle, without Databricks | `docs/data-engineering-organization-proposal.md`. It's a proposal, not yet implemented | Databricks (216), CI/CD (98). *"How do you structure and deploy pipeline code?"* |
| 12 | Observability with Prometheus and Grafana for a data platform | To be built | Observability/monitoring (57). *"How do you know a pipeline failed or is late?"* |
| 13 | Ingesting a REST API into the lakehouse | To be built (vault project note: "Ingestion from a REST API, Planned") | APIs (62). *"How do you handle pagination, rate limits and incremental API loads?"* |

## 3. Notes

- **EKS Auto Mode vs. Cluster Autoscaler:** dropped as its own post. Kubernetes appears in only 8 of
  the 346 job descriptions, so it can be a section of post 9.
- **High-demand gaps:** data quality (79), dbt (96), streaming/Kafka (49/24) and Databricks (216)
  don't exist in the platform today. A data quality post could follow if lab 3.17 (data quality
  checks) is built.
- **Web check:** prep guides agree that idempotency, CDC vs. timestamp-based incremental loads, SCD2
  with MERGE, and Spark tuning are frequent senior questions. That's why posts 3, 5, 7 and 4 get the
  interview framing. These are third-party prep blogs, not authoritative sources.

## 4. Sources

- [DataDriven: Data Engineering Interview 2026](https://www.datadriven.io/blog/data-engineering-interview-2026-whats-actually-tested-now)
- [DEV: Pipeline design, idempotency and backfills](https://dev.to/gowthampotureddi/data-pipeline-design-batch-vs-streaming-idempotency-backfills-4j5d)
- [DEV: CDC for data engineering interviews](https://dev.to/gowthampotureddi/change-data-capture-cdc-for-data-engineering-interviews-debezium-log-based-vs-trigger-based-kb2)
- [DEV: SCD for data engineering interviews](https://dev.to/gowthampotureddi/slowly-changing-dimensions-scd-for-data-engineering-interviews-type-1-2-3-6-with-sql-dbt-b91)
- [DataDriven: Keeping Data Fresh](https://datadriven.io/learn/pipeline_keeping_data_fresh_intermediate)
- [Educative: Data engineer system design interview questions](https://www.educative.io/blog/data-engineer-system-design-interview-questions)
- [techinterview.org: Data engineering interviews after the Hadoop era](https://www.techinterview.org/post/3233476132/data-engineering-interviews-after-the-hadoop-era/?format=md)
