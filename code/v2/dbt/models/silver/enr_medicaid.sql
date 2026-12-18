-- Silver: Medicaid enriched. Reporting period comes from invoice_quarter.
with src as (
    select *, cast(invoice_quarter as varchar) as reporting_period
    from {{ ref('stg_medicaid') }}
)
select
    src.*,
    {{ generate_match_key() }}  as match_key,
    {{ generate_unique_key(['claim_source', 'claim_id', 'file_name']) }} as unique_key
from src
