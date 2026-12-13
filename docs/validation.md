# Observed training evidence (December 2026)
The original exercises ran in FINANCIAL_CRIME. This repository is a reconstructed, isolated reproduction package, not a live export. Its scripts have not been executed in Snowflake since reconstruction.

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
