# Specifications — Consolidated Claims Data Platform (Version 2: architecture + dbt code)

Source: Consolidated Claims Solution Design (Tech QA Review), Draft v1. Answers from requirement-verification-questions.md (v1) and requirement-verification-questions-2.md (v2). This is the combined specification: all v1 content is kept, and version 2 adds dbt, Soda and MWAA code.

## 1. Purpose
Combine claims from Medicare Part D, Medicaid, TRICARE, PBM (Commercial) and BRG (340B) into one table (`marketaccess.unified_utilization`, Gold layer `mkt_acs_gold`; mapping name `gold_ma_consolidated_utilization`) so claims can be viewed across programs and potential disputes (same prescription claimed in multiple programs) are easy to spot.

## 2. Deliverables
**v1 (done):** An architecture document showing the pipeline end to end, the logical data model (five sources, keys, flags), and failure handling and data retention as flagged assumptions, in both Mermaid and ASCII. Plus a diagram validator with tests.

**v2 (new):** Working-skeleton code on top of the v1 architecture, under `code/v2/`:
- **dbt project** (adapter: **dbt-redshift**) with:
  - dbt sources and staging models for the five sources.
  - The Consolidated Claims Gold model (UNION ALL of the five enriched sources).
  - Both keys and all match and dispute flags.
- **Soda checks** for Bronze, Silver and Gold.
- **MWAA (Airflow) DAG**, one daily DAG running dbt then Soda.

Workflow type: Simple.

## 3. Scope
**In scope**
- Union of five sources into one common layout.
- Unique Key per source row; Utilization Match Key across sources.
- Customer (MDM), corporate parent, top parent, HRSA Parent 340B ID.
- Match flags per source, Potential Dispute flag, Claim Match Status.
- PBM institutional match and PBM manual dispute flags (PBM only).
- v2: dbt project, staging models, Gold model, Soda checks, MWAA DAG.

**Out of scope**
- Cross-source deduplication (claims are linked, never merged).
- Changes to upstream source-level matching or enrichment.
- DEA, HIN or missing NCPDP lookups from reference tables (future decision).
- v2: Fivetran, Census and Tableau configuration; Terraform or deployment of MWAA; real column-level source schemas (not in the design document).

## 4. Functional requirements: pipeline
1. Source files arrive by SFTP, AppFlow, API or email into the **Raw S3** bucket.
2. **Fivetran** ingests raw files and writes Parquet to the **Staging** bucket (replaces AWS Glue).
3. **Pre-Bronze**: Redshift Spectrum external tables (`ext_comm_mkt_acs_raw`) query Parquet in place.
4. **dbt** jobs load and transform through Redshift layers `mkt_acs_bronze`, `mkt_acs_silver`, `mkt_acs_gold`. Each source is enriched separately, then the five enriched tables are combined in Gold.
5. **Soda** runs data quality checks on Bronze, Silver and Gold.
6. **MWAA** (managed Airflow) orchestrates all steps end to end.
7. **Tableau** reads Gold; **Census** pushes selected data to Salesforce.

## 5. Functional requirements: data model
- Records combined with UNION ALL; every source row appears once; row counts equal source counts.
- All sources mapped to common columns: claim IDs, product, pharmacy, customer, corporate parent, quantity and dollars, match flags, 340B details, load info (`claim_source`, `file_name`, `load_date`).
- **Unique Key** (MD5 of source-specific fields): unique per row, traces to source, not used for dedupe.
  - Medicare: report_id, pharmacy_id, ndc, rx_number, detail_ref_number, date_of_service
  - Medicaid: ndc, date_of_service, npi, rx_id, sparc_id, invoice_quarter
  - TRICARE: pharmacy_id, ndc, date_of_service, rx_number, claim_authorization, claim_period
  - BRG: rx_number, service_provider_id, date_of_service, date_prescribed, created_at
  - PBM: util_hdr_id, util_det_id, pharmacy_claim_id, product_ref_id, rx_number, date_filled
- **Utilization Match Key**: hashed Rx number + NPI + NDC + reporting period; not unique; groups related claims. The same prescription in different quarters gets different keys.
- **Match flags**: is_medicare_match, is_medicaid_match, is_tricare_match, is_pbm_match, is_brg_match, set on both sides of a match. Upstream matching uses Rx hash + NDC + NPI within ±5 days; PBM-from-BRG uses Rx hash + NDC + ±5 days (no NPI).
- **Potential Dispute flag**: Y when a claim matches any other source (Medicare, Medicaid, TRICARE, BRG); PBM comes from its rule engine.
- **Claim Match Status**: Unmatched or Potential Dispute (PBM also "Matched").
- **PBM-only**: institutional match, manual dispute (manual business dispute file), rule dispute ID (business_rule_id).
- **Derived columns**: bottles_qty = quantity / 30; reporting_period from date of service (Medicaid uses invoice_quarter); product from product dimension by NDC; customer from customer master (NPI corporate parent table for Medicare/Medicaid); ce_parent340bid from HRSA gold table; total_paid_amount per source (not available for BRG).

## 5a. v2 code requirements (dbt, Soda, MWAA)
**dbt**
- Adapter dbt-redshift; project files: `dbt_project.yml`, `profiles.yml` example (no secrets), `packages.yml` if needed.
- Sources declared per source against the Pre-Bronze external schema `ext_comm_mkt_acs_raw`. The design has no column-level schemas, so staging models use the common columns and key fields named in this spec; other source columns are **placeholders marked TODO**.
- Layers: staging (Bronze), enriched per source (Silver), consolidated (Gold) in schemas `mkt_acs_bronze`, `mkt_acs_silver`, `mkt_acs_gold`.
- Gold model `gold_ma_consolidated_utilization`: UNION ALL of five enriched models, with `unique_key` (MD5 of the source-specific fields above) and `utilization_match_key` (hash of rx_number_h + NPI + NDC + reporting_period).
- **Full match logic** (decided): match on Rx hash + NDC + NPI within ±5 days; PBM-from-BRG on Rx hash + NDC + ±5 days without NPI. Flags set on **both sides** of each match; then potential_disputes_flag and claim_match_status derived. PBM institutional match, manual dispute and rule dispute ID as PBM-only columns. Derived columns as in section 5.
- dbt tests: unique and not_null on unique_key; accepted values for claim_match_status; row count in Gold equals the sum of Silver sources (singular test).

**Soda** (decided: Bronze, Silver and Gold)
- Checks for row count > 0, unique key (Gold unique_key), not-null on key columns, and row-count reconciliation Gold vs sources.

**MWAA DAG** (decided: one daily DAG)
- Tasks: dbt run (Bronze, Silver, Gold) then dbt test then Soda scans; retries and failure alerts (email callback); Soda failure blocks downstream tasks; idempotent per load date (matches A1).

## 6. Sources and enrichment references
| Source | Customer / 340B from | Load cadence |
|---|---|---|
| Medicare Part D | NPI corporate parent table; HRSA | Quarterly |
| Medicaid | NPI corporate parent table; HRSA | Quarterly |
| TRICARE | Customer master; HRSA | Quarterly |
| PBM (Commercial) | Customer master hierarchy; HRSA; rule engine | Daily |
| BRG (340B) | Covered entity mappings, customer master, affiliations, Market Access overrides | Daily |

## 7. Non-functional requirements
- Consolidated table refreshes daily, reflecting the latest data per source.
- Layered architecture Raw, Pre-Bronze, Bronze, Silver, Gold; consolidation only in Gold.
- All transformation logic in dbt (version-controlled, repeatable).
- Rx numbers hashed (`rx_number_h`); BRG dates de-identified and unhashed upstream.
- No data loss; row counts reconcile to source.
- Query performance within agreed time (TC-015 passed).
- Naming: `mkt_acs_<layer>` schemas, `gold_ma_<subject>` tables. Mapping vs build table name differs (to confirm).
- v2: no credentials in code; connection details via environment variables.

## 8. Assumptions proposed by the architecture (flagged)
- **A1 Failure handling (to confirm):** MWAA task retries with alerting on failure; Soda check failures raise alerts and block downstream runs; reruns are idempotent per load date.
- **A2 Data retention (to confirm):** rolling window (for example 2019 to date) on the Gold table to keep queries fast.
- Unique Key is unique per source row; match flags set on both sides; upstream enrichment kept as is; 340B Parent IDs inherited from HRSA enrichment.
- **A3 (v2):** source column names beyond those in this spec are placeholders (TODO) until real schemas are provided; the code is a skeleton that cannot run against real data until they are filled in.

## 9. Known limits
- Same prescription in different quarters yields different Match Keys.
- Institutional matching only for PBM and TRICARE.
- Customer, pharmacy and 340B coverage depend on source data quality.
- NCPDP null for Medicaid and BRG; DEA and HIN not populated.
- days_supply unavailable for BRG and PBM.

## 10. Open items from the review (shown on the diagram as notes)
1. PBM "Matched" status as a third value (75,379 rows).
2. NULL vs 'N' for potential_disputes_flag (BRG and PBM are NULL).
3. 94 Medicaid rows with NPI not 10 digits.
4. TC-018 expected result contradicts its title.
5. Data retention window (see A2).
6. DEA and HIN from reference tables in a later release.

## 11. Validation status
18 test cases in the Testing Tracker: passed TC-002 to TC-006, TC-011, TC-015; in progress TC-001, TC-007 to TC-010, TC-012 to TC-014; not run TC-016 to TC-018. Current totals: 820,272 rows (PBM 621,961; Medicare 95,732; BRG 92,496; Medicaid 6,345; TRICARE 3,738); 162,563 potential disputes.
