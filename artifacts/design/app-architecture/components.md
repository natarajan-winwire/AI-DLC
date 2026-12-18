# Components

| # | Component | Purpose and responsibilities | Interface |
|---|---|---|---|
| C1 | Source Landing (Raw S3) | Receives files from SFTP, AppFlow, API, email for Medicare, Medicaid, TRICARE, PBM, BRG. Immutable raw storage. | Files in S3 prefixes per source |
| C2 | Fivetran Ingestion | Reads Raw S3, writes Parquet to Staging bucket (replaces AWS Glue). | Raw files in, Parquet out |
| C3 | Staging Bucket and Pre-Bronze | Parquet storage plus Redshift Spectrum external tables (`ext_comm_mkt_acs_raw`) queried in place. | External tables |
| C4 | Bronze Layer (`mkt_acs_bronze`) | dbt-loaded per-source tables, minimal change, adds load info (claim_source, file_name, load_date). | Redshift tables |
| C5 | Silver Layer (`mkt_acs_silver`) | Per-source enrichment: product by NDC, customer hierarchy, HRSA 340B parent, reporting period, bottles_qty, match flags, Unique Key and Utilization Match Key. | Redshift tables |
| C6 | Gold Layer (`mkt_acs_gold`) | UNION ALL of five enriched sources into `marketaccess.unified_utilization` (`gold_ma_consolidated_utilization`); Potential Dispute flag and Claim Match Status. | Consolidated table |
| C7 | Reference Data | Product dimension, customer master and hierarchy, NPI corporate parent table, HRSA gold table, covered entity mappings, PBM rule engine, manual dispute file. | Lookup tables |
| C8 | Data Quality (Soda) | Checks on Bronze, Silver, Gold (row counts reconcile, key uniqueness, NPI format). | Check results and alerts |
| C9 | Orchestration (MWAA) | Airflow DAGs sequence ingestion, dbt, Soda; retries and alerts. | DAG runs |
| C10 | Transformation Code (dbt) | Version-controlled models and tests for all layers. | dbt run and test |
| C11 | Consumers (Tableau, Census) | Tableau reads Gold; Census syncs selected data to Salesforce. | SQL read, reverse ETL |
