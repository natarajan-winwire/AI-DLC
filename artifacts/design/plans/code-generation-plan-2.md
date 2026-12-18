# Code Generation Plan (Version 2) - Consolidated Claims dbt, Soda and MWAA

## Unit Context
- Unit: Consolidated Claims (single unit, greenfield). Version 2 adds the dbt-redshift project, Soda checks and one MWAA DAG under `code/v2/`. Version 1 code (diagrams, validator, tests) is kept untouched as copied.
- Source design: specs-2.md, app-architecture-2.md, components-2.md, business-logic-model-2.md, business-rules-2.md, domain-entities-2.md.
- Stories: none (User Stories skipped). Traceability uses the approved requirement: "Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md)".
- Assumption A3: columns beyond those named in the spec are TODO placeholders; the skeleton cannot run on real data until real schemas are supplied.
- No credentials in code: connections use environment variables.

## Steps
- [x] **Step 1 - dbt foundation.** dbt_project.yml, profiles.yml.example, sources.yml, the three macros (unique key, match key, match flag), the five staging models and staging schema.yml, requirements.txt.
- [ ] **Step 2 - Silver, Gold and dbt tests.** Five enriched Silver models, Gold UNION ALL model with match flags, dispute flag and status, schema tests, singular row-count test.
- [ ] **Step 3 - Soda, DAG and documentation.** Soda configuration and checks for Bronze, Silver and Gold, the daily MWAA DAG, README, and the code summary in artifacts.

## Integrity checks (static, by reading)
- Every `ref()` and `source()` resolves to a model or source declared in this project.
- Macro names used in models match macro definitions.
- DAG task order matches app-architecture-2.md section 5.
- Python packages used by the DAG (apache-airflow) are listed in requirements.txt.

## File to User Story Map

| File path | User stories |
|-----------|--------------|
| code/v2/requirements.txt | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/dbt_project.yml | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/profiles.yml.example | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/sources.yml | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/macros/build_unique_key.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/macros/build_match_key.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/macros/match_flag.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/staging/stg_medicare.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/staging/stg_medicaid.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/staging/stg_tricare.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/staging/stg_pbm.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/staging/stg_brg.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/staging/schema.yml | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/silver/enr_medicare.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/silver/enr_medicaid.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/silver/enr_tricare.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/silver/enr_pbm.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/silver/enr_brg.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/silver/schema.yml | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/gold/gold_ma_consolidated_utilization.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/models/gold/schema.yml | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dbt/tests/assert_gold_rowcount_equals_silver.sql | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/soda/configuration.yml | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/soda/checks/bronze.yml | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/soda/checks/silver.yml | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/soda/checks/gold.yml | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/dags/consolidated_claims_daily.py | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |
| code/v2/README.md | Consolidated Claims dbt code, Soda checks and MWAA DAG (specs-2.md) |

Planned `code/` files: 28. Distinct paths in map: 28.
