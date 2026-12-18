# Services

| Service | Responsibility | Orchestrates |
|---|---|---|
| Ingestion Service | Land, convert and expose raw data per source | C1, C2, C3 |
| Transformation Service | dbt build of Bronze, Silver (per-source enrichment) and Gold (consolidation) | C4, C5, C6, C7, C10 |
| Data Quality Service | Soda checks after each layer; failures alert and block downstream (assumption A1) | C8 |
| Orchestration Service | MWAA DAG per source cadence (Medicare, Medicaid, TRICARE quarterly; PBM, BRG daily); consolidated table refreshed daily; retries with alerts; idempotent reruns per load date | C9 plus all services |
| Consumption Service | Tableau reads and Census pushes to Salesforce | C11 |

## Orchestration pattern
Ingest -> Bronze -> Soda -> Silver -> Soda -> Gold -> Soda -> Consumers. Each Soda gate must pass before the next step starts.
