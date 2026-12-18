# Component Methods (high-level signatures)

Detailed business rules are defined in Functional Design.

| Component | Method | Input -> Output | Purpose |
|---|---|---|---|
| C1 | land_file(source, file) | file -> S3 object | Store raw file unchanged |
| C2 | sync_to_staging(source) | raw files -> Parquet | Convert and stage |
| C3 | expose_external_table(source) | Parquet -> external table | Query in place |
| C4 | load_bronze(source, load_date) | external table -> bronze table | Load with load info columns |
| C5 | enrich_source(source, load_date) | bronze + reference data -> silver table | Enrich, flag, key |
| C5 | build_unique_key(source_fields) | fields -> MD5 hash | Row traceability key |
| C5 | build_match_key(rx_h, npi, ndc, period) | fields -> hash | Group related claims |
| C5 | set_match_flags(source) | silver tables -> is_*_match flags | Rx hash + NDC + NPI within 5 days |
| C6 | consolidate(load_date) | five silver tables -> gold table | UNION ALL, dispute flag, status |
| C8 | run_checks(layer, load_date) | table -> pass or fail | Quality gate |
| C9 | run_pipeline(load_date) | schedule -> DAG run | Orchestrate, retry, alert |
| C11 | read_gold() / sync_to_salesforce(selection) | gold -> dashboards / Salesforce | Consumption |
