# Components (Version 2)

v1 components C1-C11 are kept. v2 refines C4, C5, C6, C8, C9 and C10 into concrete code components under `code/v2/`.

| # | Component | Purpose and responsibilities | Interface |
|---|---|---|---|
| C1 | Source Landing (Raw S3) | Receives files from SFTP, AppFlow, API, email for Medicare, Medicaid, TRICARE, PBM, BRG. Immutable raw storage. | Files in S3 prefixes per source |
| C2 | Fivetran Ingestion | Reads Raw S3, writes Parquet to Staging bucket (replaces AWS Glue). Out of v2 code scope. | Raw files in, Parquet out |
| C3 | Staging Bucket and Pre-Bronze | Parquet storage plus Redshift Spectrum external tables (`ext_comm_mkt_acs_raw`) queried in place. Declared as dbt sources in v2. | External tables |
| C4 | Bronze Layer (`mkt_acs_bronze`) | **dbt staging models** `stg_<source>` (five), one per source: select common columns and key fields from the dbt source, other columns TODO placeholders, add load info (claim_source, file_name, load_date). | Redshift tables/views |
| C5 | Silver Layer (`mkt_acs_silver`) | **dbt enriched models** `enr_<source>` (five): product by NDC, customer hierarchy, HRSA 340B parent, reporting_period, bottles_qty, unique_key, utilization_match_key. | Redshift tables |
| C6 | Gold Layer (`mkt_acs_gold`) | **dbt model** `gold_ma_consolidated_utilization`: UNION ALL of five enriched models, full match logic (flags on both sides), potential_disputes_flag, claim_match_status, PBM-only columns. | Consolidated table |
| C7 | Reference Data | Product dimension, customer master and hierarchy, NPI corporate parent table, HRSA gold table, covered entity mappings, PBM rule engine, manual dispute file. Declared as dbt sources in v2. | Lookup tables |
| C8 | Data Quality (Soda) | **Soda project** (`soda/`): configuration.yml (env-var connection) and checks files for Bronze, Silver, Gold: row count > 0, not-null keys, Gold unique_key, Gold vs sources reconciliation. | Soda scan results, alerts |
| C9 | Orchestration (MWAA) | **One daily Airflow DAG** (`dags/consolidated_claims_daily.py`): dbt run, dbt test, Soda scans; retries, email failure callback, Soda failure blocks downstream. | DAG runs |
| C10 | Transformation Code (dbt) | **dbt-redshift project** (`dbt/`): dbt_project.yml, profiles.yml.example, sources, models, macros (unique key, match key, flag logic), tests (generic and singular). | dbt run and test |
| C11 | Consumers (Tableau, Census) | Tableau reads Gold; Census syncs selected data to Salesforce. Out of v2 code scope. | SQL read, reverse ETL |

## v2 code layout (under `code/v2/`)
```
code/v2/
  dbt/
    dbt_project.yml
    profiles.yml.example
    models/
      sources.yml
      staging/      stg_medicare, stg_medicaid, stg_tricare, stg_pbm, stg_brg (+ schema.yml)
      silver/       enr_medicare, enr_medicaid, enr_tricare, enr_pbm, enr_brg
      gold/         gold_ma_consolidated_utilization (+ schema.yml)
    macros/         build_unique_key, build_match_key, match_flag
    tests/          assert_gold_rowcount_equals_silver.sql
  soda/
    configuration.yml
    checks/         bronze.yml, silver.yml, gold.yml
  dags/
    consolidated_claims_daily.py
```
