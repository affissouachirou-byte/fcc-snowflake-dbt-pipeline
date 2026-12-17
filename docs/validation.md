# Historical training observations and reproducibility status

The original exercises were executed in the FINANCIAL_CRIME database in December 2026. The results below are transcribed training observations, not independently authenticated execution logs.

This repository contains a simplified reconstruction targeting the isolated FCC_PORTFOLIO_LAB database. It is not a direct export of the original implementation. The reconstructed scripts were exercised separately on 17 December 2026; see the controlled execution below.

The historical silent-exclusion experiment and invalid-update sequence differ from the published invalid-insert recovery scenario. Historical results must therefore be distinguished from the subsequent controlled execution of the reconstructed implementation.

| Original exercise | Observed result |
|---|---|
| Initial incremental merge | FP 6, TP 5, REVIEW 3 |
| Silent exclusion | Stream empty after invalid decision was filtered |
| Fail-fast task | FAILED, DQ_ERROR: Invalid screening record |
| Stream retention | Pending update pair remained visible |
| Recovery | FP 6, TP 6, REVIEW 3 |
| Repeat without source changes | Same KPI totals |
| Final aggregate reconciliation | Bronze 15, Silver 15, Gold 15 |
| dbt tests | 4 pass; invalid decision 3 pass / 1 fail; recovery 4 pass |
| dbt build (including 2 template models) | 8 pass; failure 6 pass / 1 error / 1 skip; recovery 8 pass |

Original failure sequence (2026-12-12, UTC-8): Silver failed at 07:06, recovered at 07:08 with Gold successful; repeated run at 07:12 succeeded. These are transcribed observations, not independently captured audit logs.

Limits: small synthetic dataset, insert/update CDC only, no permanent-delete handling, no duplicate incoming-batch protection, no nonempty replay test, no record-level completeness proof, no atomic cross-task publication or access gate. dbt views can expose invalid data despite a downstream skip. FP/TP/REVIEW are synthetic labels, not actual sanctions determinations.

## Controlled sandbox validation — 17 December 2026

Baseline repository commit: [7cb211c](https://github.com/affissouachirou-byte/fcc-snowflake-dbt-pipeline/commit/7cb211ccfc866e5362f66040ff0625f4a18a7418). The Snowflake SQL scripts and dbt files were executed in a fresh, isolated learning environment, with a necessary task-creation correction applied during the session. The corrected task definition is included in this repository; the workflow was not rerun from a second fresh database after publication.

Environment: Snowsight; database FCC_PORTFOLIO_LAB; X-Small COMPUTE_WH warehouse; ACCOUNTADMIN for the isolated exercise (not a recommended production role); dbt target dev, DBT_LAB schema, eight threads, Snowflake adapter 1.9.2.

### Snowflake observations

| Scenario | Expected | Observed evidence |
|---|---|---|
| 01 setup | 12 raw alerts; FP 6, TP 4, REVIEW 2 | Matched |
| 02 medallion | Bronze/Silver/Gold each 12; empty stream | Counts matched; empty stream reported |
| 03 tasks | Create both tasks | Initial procedural task creation returned unexpected EOF in Snowsight; wrapping the full CREATE TASK statement in EXECUTE IMMEDIATE with dollar delimiters succeeded; both tasks appeared in SHOW TASKS |
| A: valid CDC batch | FP 6, TP 5, REVIEW 3 | Gold matched; task history showed Silver and Gold SUCCEEDED |
| B: invalid INSERT | Silver failure, no Gold execution, CDC retained | Task history showed Silver FAILED with DQ_ERROR and no child execution in the displayed history for that run; stream displayed alert 15, UNKNOWN, INSERT |
| C: recovery | FP 6, TP 6, REVIEW 3 | Gold matched after repair; recovery task-history rows were not supplied separately |
| D: repeat without new changes | Unchanged KPIs and empty stream | Empty stream reported and final aggregate counts matched; post-repeat per-decision distribution and task-history rows were not separately supplied |
| Final aggregate reconciliation | Bronze/Silver/Gold each 15 | Matched |

### dbt observations

| Build | PASS | WARN | ERROR | SKIP | TOTAL | Reported duration |
|---|---:|---:|---:|---:|---:|---:|
| Normal | 6 | 0 | 0 | 0 | 6 | 2.38 s |
| Controlled invalid staging decision | 4 | 0 | 1 | 1 | 6 | 2.23 s |
| Restored model | 6 | 0 | 0 | 0 | 6 | 3.14 s |

The normal and recovery builds each executed two view models and four data tests. The controlled failure was the accepted-values test, which reported one failing result; the dependent operation was skipped. The original staging expression was restored and the recovery build succeeded. The controlled dbt failure did not change the Bronze source data.

Evidence basis: results and Snowsight screenshots supplied during the guided run (including task states and query identifiers for scenarios A and B, CDC retention, aggregate counts and the three dbt summaries). This document transcribes the observed results; raw screenshots and account-specific query identifiers are retained privately, not published. No independent third-party verification or machine-readable execution artefacts are claimed.

Scope exclusions: record-level reconciliation was explicitly deferred; the Silver uniqueness check outside dbt, permanent deletes, incoming-batch duplicates, nonempty-batch replay, atomic publication, scaling and production deployment were not validated. The child-task suspension after testing was not separately confirmed. The earlier training and this sandbox validation are distinct. No claim of production readiness or independent reproducibility is made.
