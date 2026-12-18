# Services (Version 2)

| Service | Responsibility | Orchestrates |
|---|---|---|
| Ingestion Service | Land, convert and expose raw data per source (Fivetran, Spectrum; not coded in v2) | C1, C2, C3 |
| Transformation Service | dbt-redshift build of Bronze (staging), Silver (per-source enrichment) and Gold (consolidation and match logic) | C4, C5, C6, C7, C10 |
| Data Quality Service | Soda scans on Bronze, Silver, Gold; failures alert and block downstream (A1) | C8 |
| Orchestration Service | One daily MWAA DAG running dbt then Soda; retries with alerts; idempotent per load date | C9 plus above services |
| Consumption Service | Tableau reads and Census pushes to Salesforce (not coded in v2) | C11 |

## Orchestration pattern (v2 DAG)
`dbt_run_bronze` -> `soda_scan_bronze` -> `dbt_run_silver` -> `soda_scan_silver` -> `dbt_run_gold` -> `dbt_test` -> `soda_scan_gold`.
Each task fails the run on error; downstream tasks do not start (A1). Default retries 2, retry delay 5 minutes, email on failure. Load date passed as Airflow `ds` and as a dbt variable `load_date`, so reruns for the same date replace the same rows.

Source cadence note: the DAG is daily; quarterly sources (Medicare, Medicaid, TRICARE) simply reprocess their latest data each day.

## Configuration
No credentials in code. Redshift connection for dbt and Soda read from environment variables (host, port, user, password, database); Airflow supplies them from MWAA environment or secrets backend.
