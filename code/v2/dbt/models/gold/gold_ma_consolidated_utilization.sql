-- Gold: Consolidated Claims. UNION ALL of the five Silver models, then match flags,
-- dispute flag and status. Flags use EXISTS so no row is duplicated, and are set on
-- both sides of every match. PBM <-> BRG matches on Rx hash + NDC only (no NPI).
with unioned as (

    {%- set sources = [
        ('enr_medicare', false),
        ('enr_medicaid', false),
        ('enr_tricare', false),
        ('enr_pbm', true),
        ('enr_brg', false)
    ] -%}
    {% for model_name, has_dispute_cols in sources %}
    select
        unique_key, match_key, claim_source, claim_id, rx_number_h, ndc, npi, ncpdp,
        date_of_service, quantity, total_paid_amount, reporting_period, file_name, load_date,
        {% if has_dispute_cols -%}
        institutional_match, manual_dispute, rule_dispute_id
        {%- else -%}
        null::boolean as institutional_match,
        null::boolean as manual_dispute,
        null::varchar as rule_dispute_id
        {%- endif %}
    from {{ ref(model_name) }}
    {% if not loop.last %}union all{% endif %}
    {% endfor %}

),

flagged as (
    select
        u.*,
        {{ match_flag('MEDICARE') }}                    as match_medicare_flag,
        {{ match_flag('MEDICAID') }}                    as match_medicaid_flag,
        {{ match_flag('TRICARE') }}                     as match_tricare_flag,
        {{ match_flag('PBM', use_npi=(false)) }}        as match_pbm_flag,
        {{ match_flag('BRG', use_npi=(false)) }}        as match_brg_flag,
        case when coalesce(u.manual_dispute, false)
                  or u.rule_dispute_id is not null
             then true else false end                   as dispute_flag
    from unioned u
)

select
    *,
    case
        when dispute_flag then 'DISPUTED'
        when match_medicare_flag or match_medicaid_flag or match_tricare_flag
             or match_pbm_flag or match_brg_flag then 'MATCHED'
        else 'UNMATCHED'
    end as claim_status
from flagged
