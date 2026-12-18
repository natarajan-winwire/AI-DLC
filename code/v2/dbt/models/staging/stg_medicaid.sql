-- Bronze staging: Medicaid. No NCPDP. Reporting period comes from invoice_quarter.
select
    'MEDICAID'::varchar        as claim_source,
    claim_id                   as claim_id,
    rx_number_h                as rx_number_h,
    ndc                        as ndc,
    npi                        as npi,
    null::varchar              as ncpdp,
    date_of_service            as date_of_service,
    quantity                   as quantity,
    total_paid_amount          as total_paid_amount,
    invoice_quarter            as invoice_quarter,
    file_name                  as file_name,
    '{{ var("load_date") }}'::date as load_date
    -- TODO (A3): add remaining Medicaid source columns once the real schema is supplied.
from {{ source('ext_comm_mkt_acs_raw', 'medicaid') }}
