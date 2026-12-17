# Financial Crime Data Engineering — Snowflake & dbt

A hands-on financial-crime compliance data engineering learning prototype using synthetic screening alerts. Implements Snowflake Medallion architecture, incremental change-data processing, data-quality checks, task orchestration, aggregate reconciliation, and dbt transformations and tests.

The published implementation is reconstructed from previously executed training exercises. The reconstructed workflow was exercised in an isolated Snowflake sandbox on 17 December 2026, with a task-creation correction incorporated into the repository. **Not production-ready.**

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
The Snowflake task graph and dbt models are independent processing paths sharing synthetic Bronze source data. dbt does not orchestrate the Snowflake task graph.

Snowflake applies fail-fast validation to incoming CDC INSERT records before merging them into Silver. dbt applies declarative tests to its staging view and can skip downstream model execution during a failed build. These tests do not constitute an access-control or atomic publication gate.

## Reproduce
1. Review SQL before execution. Use an isolated sandbox, an existing authorised warehouse (`COMPUTE_WH` or substitute yours), and suitable privileges. Snowflake compute may incur charges. No recurring task schedule is configured.
2. Run `snowflake/01_setup.sql`, `02_medallion.sql`, `03_tasks.sql` in order. In Snowsight submit the complete dollar-delimited EXECUTE IMMEDIATE statement in the task script as a single unit. Setup deliberately fails if the sandbox database exists; do not run later statements if setup fails. The CSV is a reference copy of the seed rows, which are inserted by SQL.
3. Run `04_control_scenarios.sql` **one section at a time**, checking `05_monitoring.sql` after each asynchronous task execution. Suspend the child after the last test.
4. Follow [dbt setup](dbt/README.md) to run the separate dbt workflow in Snowsight. Do not copy credentials into the repository.

## Results and validation status
A controlled sandbox execution on 17 December 2026 demonstrated the initial 12-record load, valid incremental changes to 14 records, intentional data-quality failure and CDC retention, recovery to 15 records (FP = 6, TP = 6, REVIEW = 3), and final aggregate reconciliation (15 in each layer). An empty stream was reported after repeat execution.

The reconstructed dbt project contains two models and four tests. Observed build results: normal 6 pass; controlled invalid decision 4 pass / 1 error / 1 skip; recovery 6 pass.

The original task-creation statement failed in Snowsight; the dollar-delimited EXECUTE IMMEDIATE wrapper succeeded and is now included in the task script. This was a guided sandbox run with that correction, not an independent clean rerun of the final published revision. Evidence, scope and historical training observations are documented in [docs/validation.md](docs/validation.md).

## Technical competencies
Snowflake SQL, Medallion architecture, Streams and change-data capture, incremental MERGE, task dependencies, Snowflake Scripting, exception handling, transaction rollback, aggregate data reconciliation, dbt SQL transformations, YAML configuration, source/ref lineage, declarative data-quality tests and build failure propagation.

## Limitations
This is a small-scale learning prototype using synthetic data. It has not been deployed to production or benchmarked at scale.

The implementation does not provide permanent-delete handling, incoming-batch duplicate protection, comprehensive data-quality validation, record-level reconciliation, nonempty-batch replay validation, or atomic publication across processing layers.

Validation is based on reported Snowsight results and screenshots, not independently authenticated execution logs. Record-level reconciliation and several additional controls remain untested. No credentials or account-specific execution profile are included.
