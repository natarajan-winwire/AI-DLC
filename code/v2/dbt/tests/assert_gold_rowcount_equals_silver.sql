-- Singular test: Gold must hold exactly as many rows as the five Silver models combined.
-- Returns a row (= failure) when the counts differ.
with silver as (
    select count(*) as n from (
        select unique_key from {{ ref('enr_medicare') }}
        union all select unique_key from {{ ref('enr_medicaid') }}
        union all select unique_key from {{ ref('enr_tricare') }}
        union all select unique_key from {{ ref('enr_pbm') }}
        union all select unique_key from {{ ref('enr_brg') }}
    ) s
),
gold as (
    select count(*) as n from {{ ref('gold_ma_consolidated_utilization') }}
)
select silver.n as silver_rows, gold.n as gold_rows
from silver cross join gold
where silver.n <> gold.n
