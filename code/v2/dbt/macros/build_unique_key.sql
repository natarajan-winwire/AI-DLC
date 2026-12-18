{#- generate_unique_key: MD5 over the null-safe, pipe-delimited field list. -#}
{% macro generate_unique_key(field_list) %}
    md5(
        {%- for f in field_list -%}
        coalesce(cast({{ f }} as varchar), '')
        {%- if not loop.last %} || '|' || {% endif -%}
        {%- endfor -%}
    )
{% endmacro %}
