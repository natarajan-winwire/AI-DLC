# Business Logic Model - Consolidated Claims

## Flow
1. Each source (Medicare, Medicaid, TRICARE, PBM, BRG) is enriched separately through Bronze and Silver.
2. Map each enriched source to the common column layout.
3. Generate the **Unique Key** per row: MD5 of the source-specific field list (see business-rules.md).
4. Generate the **Utilization Match Key**: hash of Rx number hash + NPI + NDC + reporting period.
5. Apply matching between sources (upstream results are reused, not changed):
   - Rx hash + NDC + NPI within +/-5 days.
   - PBM-from-BRG: Rx hash + NDC within +/-5 days (no NPI).
6. Set `is_<source>_match` flags on both sides of each match.
7. Derive Potential Dispute flag and Claim Match Status.
8. Set PBM-only flags: institutional match, manual dispute, rule dispute ID.
9. UNION ALL the five mapped tables in Gold. No deduplication; claims are linked via the Match Key.
10. Reconcile: Gold row count per `claim_source` equals source row count.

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
Daily Gold refresh with latest data per source (Medicare, Medicaid, TRICARE load quarterly; PBM and BRG daily). Reruns are idempotent per load date (assumption A1).
