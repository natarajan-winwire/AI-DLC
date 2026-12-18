# Specifications — Consolidated Claims Data Platform Architecture

Source: Consolidated Claims Solution Design (Tech QA Review), Draft v1. Answers from requirement-verification-questions.md.

## 1. Purpose
Combine claims from Medicare Part D, Medicaid, TRICARE, PBM (Commercial) and BRG (340B) into one table (`marketaccess.unified_utilization`, Gold layer `mkt_acs_gold`; mapping name `gold_ma_consolidated_utilization`) so claims can be viewed across programs and potential disputes (same prescription claimed in multiple programs) are easy to spot.

## 2. Deliverable
An architecture document (produced in Design) showing:
- The data platform pipeline end to end.
- The Consolidated Claims logical data model (five sources, keys, flags).
- Failure handling and data retention as **flagged assumptions**.
- Diagram formats: **both Mermaid and ASCII** in markdown.

Workflow type: Simple.

## 3. Scope
**In scope**
- Union of five sources into one common layout.
- Unique Key per source row; Utilization Match Key across sources.
- Customer (MDM), corporate parent, top parent, HRSA Parent 340B ID.
- Match flags per source, Potential Dispute flag, Claim Match Status.
- PBM institutional match and PBM manual dispute flags (PBM only).

**Out of scope**
- Cross-source deduplication (claims are linked, never merged).
- Changes to upstream source-level matching or enrichment.
- DEA, HIN or missing NCPDP lookups from reference tables (future decision).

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

## 8. Assumptions proposed by the architecture (flagged)
- **A1 Failure handling (to confirm):** MWAA task retries with alerting on failure; Soda check failures raise alerts and block downstream runs; reruns are idempotent per load date.
- **A2 Data retention (to confirm):** rolling window (for example 2019 to date) on the Gold table to keep queries fast.
- Unique Key is unique per source row; match flags set on both sides; upstream enrichment kept as is; 340B Parent IDs inherited from HRSA enrichment.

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
