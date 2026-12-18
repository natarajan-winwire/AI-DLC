-- Bronze staging: BRG. No NCPDP and no paid amount.
select
    'BRG'::varchar             as claim_source,
    claim_id                   as claim_id,
    rx_number_h                as rx_number_h,
    ndc                        as ndc,
    npi                        as npi,
    null::varchar              as ncpdp,
    date_of_service            as date_of_service,
    quantity                   as quantity,
    null::numeric(18,2)        as total_paid_amount,
    file_name                  as file_name,
    '{{ var("load_date") }}'::date as load_date
    -- TODO (A3): add remaining BRG source columns once the real schema is supplied.
from {{ source('ext_comm_mkt_acs_raw', 'brg') }}
