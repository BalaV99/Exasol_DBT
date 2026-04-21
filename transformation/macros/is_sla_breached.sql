{% macro is_sla_breached(violation_column) %}
    case
        when {{ violation_column }} = 'true' or {{ violation_column }} = true then true
        else false
    end
{% endmacro %}
