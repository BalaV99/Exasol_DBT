with rep_summary as (

    select * from {{ ref('int_rep_activity_summary') }}

)

select
    -- surrogate key
    {{ dbt_utils.generate_surrogate_key(['user_id']) }}     as rep_key,

    -- natural keys / FKs
    user_id,
    userroleid                                              as user_role_id,
    cast(createddate as date)                               as created_date_id,

    -- rep details
    rep_name,
    rep_email,
    department,
    title,
    division,
    isactive,

    -- role
    role_name,
    parentroleid,

    -- opportunity metrics
    total_opportunities,
    won_opportunities,
    lost_opportunities,
    total_pipeline_amount,
    total_won_amount,
    win_rate,

    -- case metrics
    total_cases_owned,
    closed_cases,
    escalated_cases,

    -- derived
    total_opportunities - won_opportunities - lost_opportunities    as open_opportunities,
    {{ safe_divide('escalated_cases', 'total_cases_owned') }}       as escalation_rate,

    -- dates
    first_opportunity_date,
    last_opportunity_date,
    lastlogindate,
    createddate,

    -- window ranks (carried from intermediate)
    revenue_rank,
    revenue_rank_in_dept,
    running_total_won_amount

from rep_summary