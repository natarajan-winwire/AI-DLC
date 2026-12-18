# Component Methods (Version 2, high-level signatures)

Detailed business rules are defined in Functional Design (v2). v1 methods are kept; v2 maps each to its dbt, Soda or Airflow implementation.

| Component | Method | Input -> Output | Purpose |
|---|---|---|---|
| C1 | land_file(source, file) | file -> S3 object | Store raw file unchanged |
| C2 | sync_to_staging(source) | raw files -> Parquet | Convert and stage |
| C3 | expose_external_table(source) | Parquet -> external table | Query in place; dbt `source()` |
| C4 | model `stg_<source>` | dbt source -> bronze view/table | Select common + key columns, TODO placeholders, add load info |
| C5 | model `enr_<source>` | stg + reference sources -> silver table | Enrich, add keys and reporting_period |
| C5 | macro `build_unique_key(fields)` | list of columns -> MD5 | Row traceability key (source-specific field lists) |
| C5 | macro `build_match_key(rx_h, npi, ndc, period)` | columns -> hash | Group related claims |
| C6 | model `gold_ma_consolidated_utilization` | five enr models -> gold table | UNION ALL, then flags and status |
| C6 | macro `match_flag(left_source, right_source, use_npi)` | rows -> boolean | Rx hash + NDC (+ NPI) within +/-5 days; PBM-from-BRG without NPI; set on both sides |
| C6 | derive potential_disputes_flag, claim_match_status | flags -> Y/NULL, status | Per specs-2 section 5 |
| C10 | dbt test (generic) unique, not_null, accepted_values | gold -> pass/fail | unique_key unique and not null; claim_match_status values |
| C10 | dbt test (singular) assert_gold_rowcount_equals_silver | tables -> rows returned on failure | Gold count equals sum of Silver |
| C8 | soda scan `<layer>` | checks yml -> pass/fail | Row count > 0, not-null keys, Gold unique_key, reconciliation |
| C9 | DAG `consolidated_claims_daily` task `dbt_run` | load_date -> models built | Runs bronze, silver, gold |
| C9 | task `dbt_test` | -> pass/fail | Runs dbt tests |
| C9 | task `soda_scan_bronze/silver/gold` | -> pass/fail | Soda scans; failure blocks downstream |
| C9 | callback `notify_failure(context)` | task context -> email | Failure alert (A1) |
| C11 | read_gold() / sync_to_salesforce(selection) | gold -> dashboards / Salesforce | Consumption |
