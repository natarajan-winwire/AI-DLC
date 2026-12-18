# Business Logic Model - Consolidated Claims (Version 2)

Derived from specs-2.md. All v1 logic is kept; v2 adds how it is realised in dbt, Soda and MWAA.

## Flow
1. Each source (Medicare, Medicaid, TRICARE, PBM, BRG) is enriched separately through Bronze and Silver.
2. Map each enriched source to the common column layout.
3. Generate the **Unique Key** per row: MD5 of the source-specific field list (see business-rules-2.md).
4. Generate the **Utilization Match Key**: hash of Rx number hash + NPI + NDC + reporting period.
5. Apply matching between sources (upstream results are reused, not changed):
   - Rx hash + NDC + NPI within +/-5 days.
   - PBM-from-BRG: Rx hash + NDC within +/-5 days (no NPI).
6. Set `is_<source>_match` flags on both sides of each match.
7. Derive Potential Dispute flag and Claim Match Status.
8. Set PBM-only flags: institutional match, manual dispute, rule dispute ID.
9. UNION ALL the five mapped tables in Gold. No deduplication; claims are linked via the Match Key.
10. Reconcile: Gold row count per `claim_source` equals source row count.

## v2: dbt model layers (adapter dbt-redshift)
| Layer | Schema | Models | Logic |
|---|---|---|---|
| Sources | ext_comm_mkt_acs_raw | one dbt source per claim source | Spectrum external tables, read in place |
| Staging (Bronze) | mkt_acs_bronze | stg_medicare, stg_medicaid, stg_tricare, stg_pbm, stg_brg | Select common columns and key fields; rename; other columns are TODO placeholders (A3) |
| Enriched (Silver) | mkt_acs_silver | one per source | Add product, customer, parents, ce_parent340bid, bottles_qty, reporting_period, unique_key, utilization_match_key |
| Gold | mkt_acs_gold | gold_ma_consolidated_utilization | UNION ALL of five Silver models, then match flags, dispute flag, status |

## v2: macros
- `generate_unique_key(field_list)`: MD5 over the concatenated, null-safe fields.
- `generate_match_key()`: hash of rx_number_h, npi, ndc, reporting_period.
- `match_flags()`: self-join logic below.

## v2: match algorithm in Gold
1. Pair rows from different sources where rx_number_h and ndc are equal and npi is equal, with date_of_service within +/-5 days.
2. Pair PBM rows with BRG rows on rx_number_h and ndc only, within +/-5 days.
3. For each pair, set the other source's `is_<source>_match` on both rows (an EXISTS test per source, so a row is never duplicated by joining).
4. potential_disputes_flag = Y if any of Medicare, Medicaid, TRICARE or BRG match applies. PBM keeps its rule-engine value.
5. claim_match_status = Potential Dispute when flagged, else Unmatched (PBM may also be Matched, open item 1).
6. PBM-only columns are NULL for other sources.

## v2: Soda checks by layer
- Bronze: row count > 0 per staging model; not-null on key columns.
- Silver: row count > 0; not-null on unique_key and utilization_match_key.
- Gold: row count > 0; unique_key duplicate count = 0; not-null on keys; Gold rows per claim_source equal Silver rows.

## v2: MWAA DAG (one daily DAG)
Task order: dbt run bronze, Soda scan bronze, dbt run silver, Soda scan silver, dbt run gold, dbt test, Soda scan gold. A failed task stops every task after it. Retries and an email failure callback apply to all tasks. Each run is keyed by load date, so reruns replace rather than duplicate (A1).

## Derived columns
| Column | Logic |
|---|---|
| bottles_qty | quantity / 30 |
| reporting_period | from date of service; Medicaid uses invoice_quarter |
| product | product dimension looked up by NDC |
| customer, corporate parent, top parent | customer master; NPI corporate parent table for Medicare and Medicaid |
| ce_parent340bid | HRSA gold table |
| total_paid_amount | per source; not available for BRG |
| claim_source, file_name, load_date | load metadata |

## Refresh
Daily Gold refresh with latest data per source (Medicare, Medicaid, TRICARE load quarterly; PBM and BRG daily). Reruns are idempotent per load date (A1).
