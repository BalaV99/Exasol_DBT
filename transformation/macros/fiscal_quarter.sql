{% macro fiscal_quarter(date_column) %}
    'FY' || year({{ date_column }}) || '-Q' || quarter({{ date_column }})
{% endmacro %}
