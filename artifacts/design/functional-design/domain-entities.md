# Domain Entities - Consolidated Claims

```mermaid
erDiagram
  UNIFIED_UTILIZATION }o--|| PRODUCT : "by NDC"
  UNIFIED_UTILIZATION }o--o| CUSTOMER : "by NPI or master"
  CUSTOMER }o--o| HRSA_340B : "parent id"
  UNIFIED_UTILIZATION }o--o{ UNIFIED_UTILIZATION : "linked by match key"
```

## UNIFIED_UTILIZATION (marketaccess.unified_utilization, mkt_acs_gold)
| Group | Columns |
|---|---|
| Keys | unique_key, utilization_match_key |
| Claim | claim IDs, rx_number_h, date_of_service, reporting_period, quantity, bottles_qty |
| Product | ndc, product |
| Pharmacy | pharmacy IDs, npi, ncpdp (null for Medicaid, BRG) |
| Customer | customer, corporate parent, top parent |
| 340B | ce_parent340bid |
| Dollars | total_paid_amount (not for BRG) |
| Match flags | is_medicare_match, is_medicaid_match, is_tricare_match, is_pbm_match, is_brg_match |
| Dispute | potential_disputes_flag, claim_match_status |
| PBM only | institutional match, manual dispute, rule dispute ID |
| Load info | claim_source, file_name, load_date |

## Reference entities
- **PRODUCT**: product dimension keyed by NDC.
- **CUSTOMER**: customer master hierarchy; NPI corporate parent table (Medicare, Medicaid).
- **HRSA_340B**: HRSA gold table giving the 340B parent ID.
- **RULE_ENGINE**: PBM dispute rules (business_rule_id).
- **BRG_MAPPINGS**: covered entity mappings, affiliations, Market Access overrides.

## Relationships
Claims are linked, never merged, through utilization_match_key (many rows per key).
