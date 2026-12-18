{#-
  match_flags: boolean expression for "this row (alias u) has a match in another source".
  Uses EXISTS so a row is never duplicated by a join. Flags are therefore set on both
  sides of every match.
    other_source: claim_source value to look for
    use_npi:      false for the PBM <-> BRG match (Rx hash + NDC only)
    cte:          name of the unioned CTE to search
-#}
{% macro match_flag(other_source, use_npi=true, cte='unioned') %}
    case when u.claim_source <> '{{ other_source }}' and exists (
        select 1
        from {{ cte }} o
        where o.claim_source = '{{ other_source }}'
          and o.rx_number_h = u.rx_number_h
          and o.ndc = u.ndc
          {% if use_npi %}and o.npi = u.npi{% endif %}
          and abs(datediff(day, o.date_of_service, u.date_of_service)) <= {{ var('match_window_days') }}
    ) then true else false end
{% endmacro %}
