# Historical training observations and reproducibility status

The original exercises were executed in the FINANCIAL_CRIME database in December 2026. The results below are transcribed training observations, not independently authenticated execution logs.

This repository contains a simplified reconstruction targeting the isolated FCC_PORTFOLIO_LAB database. It is not a direct export of the original implementation. The reconstructed scripts have not yet been executed in Snowflake.

The historical silent-exclusion experiment and invalid-update sequence differ from the published invalid-insert recovery scenario. Historical results must therefore be distinguished from expected results for the reconstructed implementation.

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

## Published reconstruction — execution evidence

Status: pending live execution. No repository-level test results are claimed.

| Scenario | Expected result (not observed) |
|---|---|
| Initial seed | Bronze/Silver/Gold 12; FP 6, TP 4, REVIEW 2 |
| A | Bronze/Silver/Gold 14; FP 6, TP 5, REVIEW 3 |
| B | Silver fails; Gold does not run; CDC retained; Bronze 15, Silver/Gold 14 |
| C | Bronze/Silver/Gold 15; FP 6, TP 6, REVIEW 3 |
| D | Unchanged metrics; empty stream |
| dbt build | 6 pass |
| dbt invalid decision | 4 pass, 1 error, 1 skip |
| dbt recovery | 6 pass |

Record the tested commit, runtime configuration, task/query IDs, record-level reconciliation and dbt execution evidence when available.
