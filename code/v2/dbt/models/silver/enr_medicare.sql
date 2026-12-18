-- Silver: Medicare enriched with reporting period, match key and unique key.
with src as (
    select *, cast(date_trunc('quarter', date_of_service) as varchar) as reporting_period
    from {{ ref('stg_medicare') }}
)
select
    src.*,
    {{ generate_match_key() }}  as match_key,
    {{ generate_unique_key(['claim_source', 'claim_id', 'file_name']) }} as unique_key
from src
