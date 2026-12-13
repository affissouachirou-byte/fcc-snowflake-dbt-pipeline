# Financial Crime Data Engineering — Snowflake & dbt

A hands-on financial-crime compliance data engineering prototype using synthetic screening alerts. Demonstrates incremental SQL processing, data quality controls, orchestration, lineage and recovery. **Learning prototype; not production-ready.**

## Architecture
```mermaid
flowchart LR
  B[Bronze raw alerts] --> C[Stream CDC]
  C --> V{Validate}
  V -->|Valid| S[Silver MERGE]
  V -->|Invalid| F[Fail and preserve CDC]
  S --> G[Gold metrics task]
  B --> D[dbt staging view]
  D --> T[Four dbt tests]
  T -->|Pass| M[dbt metrics view]
```
The Snowflake task graph and dbt models are separate processing paths sharing synthetic source data; dbt does not orchestrate the Snowflake task graph.

## Reproduce
1. Review SQL before execution. Use an isolated sandbox, an existing authorised warehouse (`COMPUTE_WH` or substitute yours), and suitable privileges. Snowflake compute may incur charges. No recurring task schedule is configured.
2. Run `snowflake/01_setup.sql`, `02_medallion.sql`, `03_tasks.sql` in order. Setup deliberately fails if the sandbox database exists; do not run later statements if setup fails. The CSV is a reference copy of the seed rows, which are inserted by SQL.
3. Run `04_control_scenarios.sql` **one section at a time**, checking `05_monitoring.sql` after each asynchronous task execution. Suspend the child after the last test.
4. Follow [dbt setup](dbt/README.md) to run the separate dbt workflow in Snowsight. Do not copy credentials into the repository.

## Results and scope
See [observed validation evidence](docs/validation.md). The original lab reconciled 15 alerts, demonstrated a failed data-quality task followed by recovery, and passed four dbt tests. The reconstructed scripts simplify the original sequence and omit template models. Live rerun is pending; expected outcomes are not new test results.

## Technical competencies
Snowflake SQL, Medallion architecture, Streams, MERGE, Tasks, Snowflake Scripting, transaction rollback, data reconciliation, dbt SQL models, YAML, source/ref, lineage, declarative tests and build failure propagation.

## Limitations
No live customer data; no production deployment, scale benchmark, permanent deletion handling, duplicate-batch control, or complete replay validation. No credentials or account-specific execution profile are included.
