# Component Dependencies (Version 2)

| Component | Depends on | Pattern |
|---|---|---|
| C2 Fivetran | C1 | Batch file sync |
| C3 Pre-Bronze | C2 | Spectrum external tables, dbt sources |
| C4 Bronze (stg models) | C3, C10 | dbt `source()` and `ref()` |
| C5 Silver (enr models) | C4, C7, C10 | dbt `ref()` with lookup sources; macros for keys |
| C6 Gold model | C5, C10 | dbt UNION ALL plus match macro |
| C8 Soda | C4, C5, C6 | Post-layer scans |
| C9 MWAA DAG | C10, C8 (and C2 outside v2 code) | BashOperator tasks: `dbt` and `soda` CLI, task dependencies |
| C11 Consumers | C6 | SQL read, reverse ETL |

No circular dependencies. Data flows one way, Raw to Gold. Macros and tests inside C10 are shared by C5 and C6.

```mermaid
flowchart LR
  C1[Raw S3] --> C2[Fivetran]
  C2 --> C3[Staging and Pre-Bronze sources]
  C3 --> C4[Bronze stg models]
  C4 --> C5[Silver enr models]
  C7[Reference Data sources] --> C5
  C5 --> C6[Gold model]
  C6 --> C11[Tableau and Census]
  C9[MWAA DAG] -.-> C10[dbt]
  C9 -.-> C8[Soda]
  C10 -.-> C4
  C10 -.-> C5
  C10 -.-> C6
  C8 -.-> C4
  C8 -.-> C5
  C8 -.-> C6
```

## DAG task dependency (Mermaid)

```mermaid
flowchart LR
  A[dbt_run_bronze] --> B[soda_scan_bronze]
  B --> C[dbt_run_silver]
  C --> D[soda_scan_silver]
  D --> E[dbt_run_gold]
  E --> F[dbt_test]
  F --> G[soda_scan_gold]
```
