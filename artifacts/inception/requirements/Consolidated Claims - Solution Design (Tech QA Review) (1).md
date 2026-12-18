Consolidated Claims Table
Solution Design – for Tech Quality Assurance review
1. What we are building, in one paragraph
Today, claims from Medicare, Medicaid, TRICARE, PBM and BRG each live in their own enriched table, with their own column names and their own way of flagging matches. That makes it hard to answer simple questions like “has this prescription been claimed more than once across programs?”. This solution brings all five into one table with one common layout, so anyone can look at a claim, see where it came from, see who the customer is, and see whether it also shows up in another program (a potential dispute).
2. Why it matters
One place to look at claims across all five programs, instead of five.
Easier to spot potential disputes – the same prescription claimed in more than one program.
Customer, corporate parent and 340B details are reported the same way for every source.
Simpler reporting and analytics downstream (Tableau, Salesforce).
3. What is in scope (and what is not)
In scope
Combining the five claim sources into one common layout.
A Unique Key per source row and a Utilization Match Key across sources.
Customer (MDM), corporate parent, top parent and HRSA Parent 340B ID details.
Match flags per source, a Potential Dispute flag and a Claim Match Status.
PBM institutional match and PBM manual dispute flags (PBM only).
Not in scope
Removing duplicates across sources – related claims are linked, never merged.
Changing any source-level matching or enrichment logic built upstream.
Looking up DEA, HIN or missing NCPDP IDs from reference tables (future decision).
4. How the data flows
Figure 1 – High-level architecture. Fivetran now handles ingestion (it replaces AWS Glue from the earlier design).
4.1 The journey, step by step
Files arrive. Source files come in through SFTP, AppFlow, API or email and land in the Raw S3 bucket.
Fivetran picks them up. Fivetran ingests the raw files and writes them to the Staging bucket as Parquet files.
Pre-Bronze. Redshift Spectrum external tables (ext_comm_mkt_acs_raw) let us query the Parquet files without copying them.
Bronze → Silver → Gold. dbt jobs load and transform the data through each Redshift layer (mkt_acs_bronze, mkt_acs_silver, mkt_acs_gold). Each source is enriched on its own first, then the five enriched tables are combined into the Consolidated Claims table in Gold.
Quality checks. Soda runs automated data quality checks on Bronze, Silver and Gold.
Orchestration. MWAA (managed Airflow) schedules and runs every step end to end.
Consumption. Tableau reads Gold for dashboards; Census pushes selected data to Salesforce.
5. The five sources
Each source has its own column names. Before combining, every source is mapped to the same set of columns: claim IDs, product, pharmacy, customer, corporate parent, quantity and dollars, match flags, 340B details and load information. The full column-by-column mapping is in the Enriched Claims data – MVP workbook (Consolidated tab).
6. How the records are combined
We simply stack the five sources on top of each other (a UNION ALL). This means:
Every source row appears exactly once in the final table.
Row counts per source in the final table should equal the source counts.
Nothing is deduplicated across sources – that is on purpose, so we never lose a claim.
7. The two keys (most important part to test)
How the Unique Key is built per source
8. Matching and dispute flags
8.1 Match flags
Each row carries five flags: is_medicare_match, is_medicaid_match, is_tricare_match, is_pbm_match and is_brg_match. They are set on both sides of a match. For example, if a BRG claim matches a TRICARE claim, the BRG row gets is_tricare_match = ‘Y’ and the TRICARE row gets is_brg_match = ‘Y’.
Matching (done upstream in each enrichment) uses the hashed Rx number + NDC + NPI, within a ±5 day window on date of service. The PBM match from BRG uses Rx hash + NDC + ±5 days (no NPI).
8.2 Potential Dispute flag
Medicare, Medicaid, TRICARE, BRG: ‘Y’ when the claim matches any other source.
PBM: comes from the existing PBM rule engine (BRG dispute or institutional match).
8.3 Claim Match Status
A simple label built from the flags above: Unmatched or Potential Dispute (PBM also shows Matched – see open items).
8.4 PBM-only flags
PBM institutional match – driven by contract-specific rules in the PBM rule engine.
PBM manual dispute – set when the claim appears in the manually maintained business dispute file.
Rule dispute ID – the business_rule_id from the PBM rule engine.
9. Other derived columns
10. When the data refreshes
The Consolidated Claims table refreshes daily.
PBM and BRG load daily, so their new data shows up the next day.
Medicare, Medicaid and TRICARE load quarterly, so their new data shows up after each quarterly load.
The table always reflects the latest data available from each source at run time, and grows as new quarters arrive.
11. Design standards at a glance
A quick view of how the solution lines up with our platform standards. Items marked “to confirm” are not covered in the source documents and are worth checking during the review.
12. How the design is being validated
Validation is tracked in the Consolidated Claims Testing Tracker, with a SQL query for each check run against marketaccess.unified_utilization. This gives reviewers evidence that the design behaves as described. Current status:
Also listed in the tracker but not yet numbered: a corrected Medicare amount should update the existing row (not add a new one), and a check on matches where dates of service are more than 5 days apart.
12.1 What the numbers look like so far
* PBM also has 75,379 rows with status “Matched”. Counts are from TC-006, TC-010 and TC-011. No duplicate Unique Keys were found and no bottle calculation errors were found in any source.
12.2 Wider checks planned
Volume – totals by source and reporting period, reconciled to source.
Disputes – counts by source, quarter, NPI, customer and corporate parent.
Quantity and dollars – disputed bottles and dollars by quarter, source, product and customer.
Matches – match counts by source pair and quarter; flags set on both sides.
Top and bottom lists – most and least disputed NPIs, customers, parents and products.
13. Assumptions and known limits
Assumptions
The Unique Key is unique per source row and is carried over from the source.
Match flags are set on both sides of every match.
Existing enrichment and institutional match logic from each source is kept as is.
340B Parent IDs are inherited from each source’s HRSA enrichment.
Known limits
Same prescription in different quarters → different Match Keys.
Institutional matching exists only for PBM and TRICARE (not Medicare, Medicaid or BRG).
Customer, pharmacy and 340B coverage depend on source data quality.
NCPDP ID is only populated when the source sends it (Medicaid and BRG are null today).
DEA and HIN are not populated yet and may stay null.
days_supply is not available for BRG and PBM; total_paid_amount is not available for BRG.
14. Open items for the review
These came up while putting this document together from the tracker results and the mapping. We would like the review team’s view on each before sign-off:
PBM “Matched” status. The design says Claim Match Status is Unmatched or Potential Dispute, but 75,379 PBM rows show “Matched”. Confirm this is an expected third value and document it.
NULL vs ‘N’. Unmatched rows show potential_disputes_flag = ‘N’ for Medicare, Medicaid and TRICARE but NULL for BRG and PBM. Agree on one convention.
Medicaid NPI length. TC-008 found 94 Medicaid rows where NPI is not 10 digits. Decide whether to fix, pad or document as an exception.
TC-018 wording. The test title expects different Match Keys across quarters, but the expected result says “same Match Key, irrespective of quarter”. These contradict each other – fix the expected result.
Data retention. As the table grows, should we keep a rolling window (for example 2019 to date) to keep queries fast?
DEA and HIN. Should these come from provider or pharmacy master reference tables in a later release?
15. Reference documents
Consolidation Claims Table – Solution Design Document (detailed version)
Enriched Claims data – MVP.xlsx (source-to-target mapping, per-source tabs and Consolidated tab)
Consolidated Claims Testing Tracker.xlsx (test cases, SQL and results)
Item	Detail
Domain / sub-domain	Commercial / Market Access
Target table	marketaccess.unified_utilization (Gold layer, mkt_acs_gold)
Mapping sheet name: gold_ma_consolidated_utilization
Sources combined	Medicare Part D, Medicaid, TRICARE, PBM (Commercial), BRG (340B)
Refresh	Daily (Medicare, Medicaid and TRICARE land quarterly)
Version / date	Draft v1 – December 2026
The short version for reviewers
Five sources go in, one table comes out. Every source row is kept exactly once (nothing is merged or deduplicated). Two keys do the heavy lifting: a Unique Key that points back to the original row, and a Utilization Match Key that groups the same prescription across sources.
Source	What it is	Customer / 340B details come from
Medicare Part D	Medicare utilization claims	NPI corporate parent table; HRSA (NPI → 340B)
Medicaid	Medicaid utilization claims	NPI corporate parent table; HRSA (NPI → 340B)
TRICARE	TRICARE claims	Customer master; HRSA (NPI → 340B)
PBM (Commercial)	PBM claims, including rule engine dispute logic	Customer master hierarchy; HRSA (NPI → 340B)
BRG (340B)	BRG utilization records	Covered entity mappings, customer master, affiliations and Market Access overrides
	Unique Key	Utilization Match Key
What it does	Identifies one row in its own source	Groups the same prescription across sources
Built from	Source-specific IDs (differs per source – see below)	Hashed Rx number + NPI + NDC + reporting period
Unique?	Yes – one row, one key	No – many rows can share one key
Used for	Tracing back to the source row	Finding related claims and potential disputes
Used to dedupe?	No	No
Source	Fields combined (MD5 hash)
Medicare	report_id + pharmacy_id + ndc + rx_number + detail_ref_number + date_of_service
Medicaid	ndc + date_of_service + npi + rx_id + sparc_id + invoice_quarter
TRICARE	pharmacy_id + ndc + date_of_service + rx_number + claim_authorization + claim_period
BRG	rx_number + service_provider_id + date_of_service + date_prescribed + created_at
PBM	util_hdr_id + util_det_id + pharmacy_claim_id + product_ref_id + rx_number + date_filled
Watch out
Because the Match Key includes the reporting quarter, the same prescription that falls in two different quarters gets two different Match Keys. The key flags possible relationships – it is not proof of a business match.
Column	How it is worked out
bottles_qty	quantity ÷ 30, the same for all five sources
reporting_period	Derived from date of service (Medicaid uses invoice_quarter from the file)
product_name / brand	Looked up from the product dimension using NDC
mdm_id, account name & address	Customer master (or NPI corporate parent table for Medicare / Medicaid)
corp_parent / top_parent	Customer master hierarchy
ce_parent340bid	HRSA gold table (NPI → 340B mapping)
total_paid_amount	Medicare: total_gross_covered · Medicaid: amount_billed · TRICARE: requested_refund_amount · PBM: requested_rebate_amount · BRG: not available
Standard	How this solution meets it	Status
Layered architecture	Raw → Pre-Bronze → Bronze → Silver → Gold, with Consolidated Claims built only in Gold	In place
Naming conventions	Schemas follow mkt_acs_<layer>; Gold tables follow gold_ma_<subject>. Final table name differs between mapping (gold_ma_consolidated_utilization) and build (unified_utilization)	To confirm
Ingestion	Fivetran is the single ingestion tool from Raw to Staging (replaces AWS Glue)	In place
Transformation	All logic is in dbt jobs, so it is version-controlled and repeatable	In place
Orchestration	MWAA (Airflow) runs the whole pipeline end to end	In place
Data quality	Soda checks on Bronze, Silver and Gold, plus SQL validations in the testing tracker	In place
Traceability / lineage	Unique Key links every row to its source row; claim_source, file_name and load_date kept on every row	In place
Sensitive data	Rx numbers are hashed (rx_number_h); BRG dates arrive de-identified and are unhashed upstream	In place
No data loss	UNION ALL with no cross-source dedupe; row counts reconcile to source	In place
Documentation	Solution design, column-level mapping sheet and testing tracker are all maintained	In place
Retention & performance	No retention window defined yet for a table that grows every quarter	To confirm
Failure handling & alerts	Retry, alerting and rerun approach not described in current docs	To confirm
ID	Area	What we check	Status
TC-001	Completeness	Row counts by source and quarter reconcile; no duplicate Unique Keys	In progress
TC-002	Source integration	All five sources present with the right counts	Passed
TC-003	Traceability	Each row traces back to its source table via the Unique Key	Passed
TC-004	Match Key	Same prescription across sources gets the same Match Key	Passed
TC-005	Match Key	Reporting quarter is represented the same way across sources	Passed
TC-006	Duplicates	No duplicate rows per Unique Key; no false merges	Passed
TC-007	Customer enrichment	Customer MDM ID and name agree with reference data	In progress
TC-008	Pharmacy enrichment	NPI is 10 digits, NCPDP is 7 digits	In progress
TC-009	NDC / Rx	NDC, Rx number and dates are normalised correctly	In progress
TC-010	Quantity	bottles_qty = quantity ÷ 30	In progress
TC-011	Dispute logic	Dispute flag lines up with match flags	Passed
TC-012	Dispute metrics	Dispute counts and quantities add up to row-level data	In progress
TC-013	Data quality	Required fields populated; bad IDs documented	In progress
TC-014	Reporting	Dashboard totals agree with the table	In progress
TC-015	Performance	Filters and queries respond within agreed time	Passed
TC-016	Match Key	Reversals / adjustments share the original’s Match Key	Not run yet
TC-017	Match Key	Same quarter across sources → same Match Key, flagged as dispute	Not run yet
TC-018	Match Key	Different quarters → different Match Keys	Not run yet
Source	Rows	Potential disputes	Unmatched	Bottles
PBM	621,961	48,420	498,162*	396,239
Medicare	95,732	64,827	30,905	93,824
BRG	92,496	49,195	43,301	76,020
Medicaid	6,345	119	6,226	4,294
TRICARE	3,738	2	3,736	3,882
Total	820,272	162,563	582,330	574,259