with date_spine as (

    {{
        dbt_date.get_date_dimension(
            start_date = '2015-01-01',
            end_date   = '2030-12-31'
        )
    }}

),

final as (

    select
        date_day                                        as date_id,
        date_day,
        year_number                                     as year,
        month_of_year                                   as month_number,
        month_name,
        day_of_month,
        day_of_week,
        day_of_week_name,
        week_of_year,
        quarter_of_year                                 as quarter_number,
        'Q' || quarter_of_year                         as quarter_name,
        'FY' || year_number || '-Q' || quarter_of_year as fiscal_quarter,
        year_number || '-' || lpad(month_of_year::varchar, 2, '0') as year_month,

        -- useful flags
        case when day_of_week in (1, 7) then true else false end as is_weekend,
        case when date_day = date_trunc('month', date_day) then true else false end as is_month_start,
        case when date_day = (date_trunc('month', date_day) + interval '1 month' - interval '1 day')
             then true else false end                   as is_month_end,

        -- Jinja loop: generate boolean flags for each quarter
        {% for q in [1, 2, 3, 4] %}
        case when quarter_of_year = {{ q }} then true else false end as is_q{{ q }}
        {% if not loop.last %},{% endif %}
        {% endfor %}

    from date_spine

)

select * from final
