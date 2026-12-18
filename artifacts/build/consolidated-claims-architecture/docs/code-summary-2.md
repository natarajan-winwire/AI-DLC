# Code Summary (Version 2)

All code is under `code/v2/` (version 1 code untouched).

- **dbt** (`code/v2/dbt`): sources for five Spectrum tables; macros `generate_unique_key`, `generate_match_key`, `match_flag`; five staging views; five Silver tables; Gold `gold_ma_consolidated_utilization` (UNION ALL, five match flags, dispute flag, claim_status); schema tests and a row-count singular test.
- **Soda** (`code/v2/soda`): Redshift configuration from environment variables; checks for Bronze, Silver, Gold.
- **MWAA DAG** (`code/v2/dags/consolidated_claims_daily.py`): bronze run, bronze Soda, silver run, silver Soda, gold run, dbt test, gold Soda; retries 2; failure callback.
- **Assumption A3:** non-spec columns are TODO placeholders.
- **Static checks:** refs and sources resolve; macro names match; DAG order matches app-architecture-2.md; apache-airflow, dbt-redshift and soda-core-redshift are in requirements.txt.
