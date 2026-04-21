{% macro classify_deal_size(amount_column) %}
    case
        when {{ amount_column }} is null then 'Unknown'
        when {{ amount_column }} < 10000 then 'Small'
        when {{ amount_column }} < 50000 then 'Medium'
        when {{ amount_column }} < 150000 then 'Large'
        else 'Enterprise'
    end
{% endmacro %}
