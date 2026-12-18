# Component Dependencies

| Component | Depends on | Pattern |
|---|---|---|
| C2 Fivetran | C1 | Batch file sync |
| C3 Pre-Bronze | C2 | Spectrum external tables |
| C4 Bronze | C3, C10 | dbt load |
| C5 Silver | C4, C7, C10 | dbt transform with lookups |
| C6 Gold | C5, C10 | dbt UNION ALL |
| C8 Soda | C4, C5, C6 | Post-layer checks |
| C9 MWAA | C2, C10, C8 | Scheduled DAG, task dependencies |
| C11 Consumers | C6 | SQL read, reverse ETL |

No circular dependencies. Data flows one way, Raw to Gold.

```mermaid
flowchart LR
  C1[Raw S3] --> C2[Fivetran]
  C2 --> C3[Staging and Pre-Bronze]
  C3 --> C4[Bronze]
  C4 --> C5[Silver]
  C7[Reference Data] --> C5
  C5 --> C6[Gold]
  C6 --> C11[Tableau and Census]
  C9[MWAA] -.-> C2
  C9 -.-> C10[dbt]
  C9 -.-> C8[Soda]
  C8 -.-> C4
  C8 -.-> C5
  C8 -.-> C6
```
