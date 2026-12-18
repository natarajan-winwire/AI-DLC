{#- generate_match_key: hash of Rx number hash + NPI + NDC + reporting period. -#}
{% macro generate_match_key() %}
    md5(
        coalesce(cast(rx_number_h as varchar), '') || '|' ||
        coalesce(cast(npi as varchar), '') || '|' ||
        coalesce(cast(ndc as varchar), '') || '|' ||
        coalesce(cast(reporting_period as varchar), '')
    )
{% endmacro %}
