# Application Architecture (Version 2) - Consolidated Claims Data Platform

Derived from specs-2.md. Components, methods, services and dependencies are detailed in components-2.md, component-methods-2.md, services-2.md and component-dependency-2.md. v1 diagrams are kept; v2 adds the code structure and the DAG.

## 1. Pipeline architecture (Mermaid)

```mermaid
flowchart TB
  subgraph Sources
    S1[Medicare Part D]
    S2[Medicaid]
    S3[TRICARE]
    S4[PBM Commercial]
    S5[BRG 340B]
  end
  S1 --> RAW
  S2 --> RAW
  S3 --> RAW
  S4 --> RAW
  S5 --> RAW
  RAW[Raw S3 bucket] --> FIV[Fivetran]
  FIV --> STG[Staging S3 Parquet]
  STG --> PRE[Pre-Bronze Spectrum ext_comm_mkt_acs_raw]
  subgraph Redshift
    PRE --> BRZ[mkt_acs_bronze stg models]
    BRZ --> SLV[mkt_acs_silver enr models per source]
    SLV --> GLD[mkt_acs_gold unified_utilization]
  end
  REF[Reference data: product, customer master, NPI parent, HRSA, rule engine] --> SLV
  DBT[dbt-redshift project] -.-> BRZ
  DBT -.-> SLV
  DBT -.-> GLD
  SODA[Soda checks] -.-> BRZ
  SODA -.-> SLV
  SODA -.-> GLD
  MWAA[MWAA daily DAG] -.-> FIV
  MWAA -.-> DBT
  MWAA -.-> SODA
  GLD --> TAB[Tableau]
  GLD --> CEN[Census] --> SF[Salesforce]
```

## 2. Pipeline architecture (ASCII)

```
Sources (SFTP / AppFlow / API / email)
 Medicare | Medicaid | TRICARE | PBM | BRG
                     |
                     v
              +-------------+
              | Raw S3      |
              +-------------+
                     |
                     v
              +-------------+
              | Fivetran    |
              +-------------+
                     |
                     v
              +-------------+
              | Staging S3  |
              | (Parquet)   |
              +-------------+
                     |
                     v
              +-------------+
              | Pre-Bronze  |
              | (Spectrum)  |
              +-------------+
                     |
                     v
 +------------ Redshift ------------+
 |  Bronze --> Silver --> Gold      |
 |  (per-source enrich, UNION ALL   |
 |   only in Gold)                  |
 +----------------------------------+
        |                    |
        v                    v
   +---------+        +----------+
   | Tableau |        | Census   |
   +---------+        +----------+
                            |
                            v
                       Salesforce

 dbt: builds all layers   Soda: checks Bronze/Silver/Gold
 MWAA: one daily DAG orchestrates dbt and Soda
```

## 3. Logical data model (Mermaid)

```mermaid
flowchart LR
  A[Medicare enriched] --> U[unified_utilization UNION ALL]
  B[Medicaid enriched] --> U
  C[TRICARE enriched] --> U
  D[PBM enriched] --> U
  E[BRG enriched] --> U
  U --> K1[Unique Key per row]
  U --> K2[Utilization Match Key]
  U --> F1[is_source_match flags both sides]
  U --> F2[Potential Dispute and Claim Match Status]
```

## 4. v2 code structure (Mermaid)

```mermaid
flowchart LR
  subgraph dbt_project
    SRC[sources.yml] --> STGM[staging stg_x five]
    STGM --> ENR[silver enr_x five]
    ENR --> GOLD[gold_ma_consolidated_utilization]
    MAC[macros: unique key, match key, match flag] --> ENR
    MAC --> GOLD
    TST[tests: unique, not_null, accepted_values, rowcount] --> GOLD
  end
  subgraph soda
    CHK[checks bronze, silver, gold]
  end
  subgraph dags
    DAG[consolidated_claims_daily]
  end
  DAG -.-> dbt_project
  DAG -.-> soda
```

## 5. v2 DAG task flow (Mermaid)

```mermaid
flowchart LR
  A[dbt_run_bronze] --> B[soda_scan_bronze]
  B --> C[dbt_run_silver]
  C --> D[soda_scan_silver]
  D --> E[dbt_run_gold]
  E --> F[dbt_test]
  F --> G[soda_scan_gold]
```

## 6. Assumptions to confirm
- A1 Failure handling: MWAA retries with alerts; Soda failure alerts and blocks downstream; idempotent reruns per load date.
- A2 Data retention: rolling window (for example 2019 to date) on Gold.
- A3 (v2): source columns beyond those named in the spec are TODO placeholders; the skeleton cannot run on real data until real schemas are supplied.

## 7. Open review items (diagram notes)
1. PBM "Matched" as a third status (75,379 rows).
2. NULL vs 'N' for potential_disputes_flag (BRG, PBM NULL).
3. 94 Medicaid rows with NPI not 10 digits.
4. TC-018 expected result contradicts its title.
5. Data retention window (A2).
6. DEA and HIN from reference tables in a later release.

## 8. Non-functional notes
Daily Gold refresh; all logic in dbt; Rx numbers hashed; row counts reconcile to source; naming `mkt_acs_<layer>` and `gold_ma_<subject>`; no credentials in code (environment variables).
