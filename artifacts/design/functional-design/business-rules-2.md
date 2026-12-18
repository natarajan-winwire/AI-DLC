# Business Rules - Consolidated Claims (Version 2)

All v1 rules are kept (BR-1 to BR-9); BR-10 to BR-13 are new for the dbt, Soda and MWAA code.

## BR-1 Unique Key
MD5 of source-specific fields. Unique per row, traces to source, never used to dedupe.
- Medicare: report_id, pharmacy_id, ndc, rx_number, detail_ref_number, date_of_service
- Medicaid: ndc, date_of_service, npi, rx_id, sparc_id, invoice_quarter
- TRICARE: pharmacy_id, ndc, date_of_service, rx_number, claim_authorization, claim_period
- BRG: rx_number, service_provider_id, date_of_service, date_prescribed, created_at
- PBM: util_hdr_id, util_det_id, pharmacy_claim_id, product_ref_id, rx_number, date_filled

## BR-2 Utilization Match Key
Hash of rx_number_h + NPI + NDC + reporting period. Not unique. The same prescription in different quarters gets different keys (known limit).

## BR-3 Matching
- Rx hash + NDC + NPI, date within +/-5 days.
- PBM-from-BRG: Rx hash + NDC, +/-5 days, no NPI.
- Institutional matching applies to PBM and TRICARE only.

## BR-4 Match flags
is_medicare_match, is_medicaid_match, is_tricare_match, is_pbm_match, is_brg_match. Set on both sides of a match.

## BR-5 Potential Dispute
Y when a claim matches any other source (Medicare, Medicaid, TRICARE, BRG). PBM value comes from its rule engine.

## BR-6 Claim Match Status
Unmatched or Potential Dispute. PBM may also be "Matched" (open item 1).

## BR-7 PBM-only
Institutional match flag, manual dispute flag (manual business dispute file), rule dispute ID (business_rule_id). NULL for other sources.

## BR-8 Integrity
- UNION ALL only; every source row appears once.
- Row counts per source reconcile to source.
- Rx numbers stay hashed (rx_number_h). BRG dates stay de-identified.
- Upstream matching and enrichment are not changed.

## BR-9 Known data gaps
NCPDP null for Medicaid and BRG; DEA and HIN not populated; days_supply unavailable for BRG and PBM.

## BR-10 dbt tests (v2)
- unique and not_null on gold unique_key.
- accepted_values on claim_match_status (Unmatched, Potential Dispute; Matched allowed for PBM pending open item 1).
- Singular test: Gold row count equals the sum of the five Silver models.
- Match flag joins must not multiply rows (Gold count check enforces this).

## BR-11 Soda checks (v2)
Row count > 0, not-null on key columns, zero duplicate unique_key in Gold, Gold vs Silver row reconciliation. A Soda failure blocks downstream tasks.

## BR-12 DAG rules (v2)
One daily DAG; fixed task order; retries and email alert on failure; idempotent per load date (A1).

## BR-13 Code hygiene (v2)
- No credentials in code; connection details come from environment variables. profiles.yml is an example only.
- Source columns not named in the spec are TODO placeholders (A3). The skeleton cannot run on real data until they are filled in.

## Open items (unresolved, not decided here)
1. PBM "Matched" as a third status (75,379 rows).
2. NULL vs 'N' for potential_disputes_flag (BRG, PBM NULL).
3. 94 Medicaid rows with NPI not 10 digits.
4. TC-018 expected result contradicts its title.
5. Retention window (A2).
6. DEA and HIN lookups later.
