with users as (

    select * from {{ ref('stg_salesforce__user') }}
    where isactive = true

),

user_roles as (

    select
        user_role_id,
        name as role_name,
        parentroleid
    from {{ ref('stg_salesforce__user_role') }}

),

opportunities as (

    select
        ownerid,
        opportunity_id,
        amount,
        iswon,
        isclosed,
        createddate,
        closedate
    from {{ ref('stg_salesforce__opportunity') }}
    where isdeleted = false

),

cases as (

    select
        ownerid,
        case_id,
        isclosed,
        isescalated,
        createddate
    from {{ ref('stg_salesforce__case') }}
    where isdeleted = false

),

rep_opps as (

    select
        ownerid,
        count(*)                                                as total_opportunities,
        count(case when iswon = true then 1 end)                as won_opportunities,
        count(case when isclosed = true and iswon = false
                    then 1 end)                                 as lost_opportunities,
        sum(amount)                                             as total_pipeline_amount,
        sum(case when iswon = true then amount else 0 end)      as total_won_amount,
        {{ safe_divide(
            'count(case when iswon = true then 1 end)',
            'count(case when isclosed = true then 1 end)'
        ) }}                                                    as win_rate,
        min(createddate)                                        as first_opportunity_date,
        max(createddate)                                        as last_opportunity_date
    from opportunities
    group by ownerid

),

rep_cases as (

    select
        ownerid,
        count(*)                                                as total_cases_owned,
        count(case when isclosed = true then 1 end)             as closed_cases,
        count(case when isescalated = true then 1 end)          as escalated_cases
    from cases
    group by ownerid

),

summary as (

    select
        -- keys
        u.user_id,
        u.userroleid,

        -- rep details
        u.firstname || ' ' || u.lastname                        as rep_name,
        u.email                                                 as rep_email,
        u.department,
        u.title,
        u.division,
        u.isactive,

        -- role enrichment
        r.role_name,
        r.parentroleid,

        -- opportunity metrics
        coalesce(o.total_opportunities, 0)                      as total_opportunities,
        coalesce(o.won_opportunities, 0)                        as won_opportunities,
        coalesce(o.lost_opportunities, 0)                       as lost_opportunities,
        coalesce(o.total_pipeline_amount, 0)                    as total_pipeline_amount,
        coalesce(o.total_won_amount, 0)                         as total_won_amount,
        o.win_rate,

        -- case metrics
        coalesce(c.total_cases_owned, 0)                        as total_cases_owned,
        coalesce(c.closed_cases, 0)                             as closed_cases,
        coalesce(c.escalated_cases, 0)                          as escalated_cases,

        -- dates
        o.first_opportunity_date,
        o.last_opportunity_date,
        u.lastlogindate,
        u.createddate,

        -- window functions: rank reps by won revenue
        row_number() over (
            order by coalesce(o.total_won_amount, 0) desc
        )                                                       as revenue_rank,

        row_number() over (
            partition by u.department
            order by coalesce(o.total_won_amount, 0) desc
        )                                                       as revenue_rank_in_dept,

        -- running total of won amount ordered by performance
        sum(coalesce(o.total_won_amount, 0)) over (
            order by coalesce(o.total_won_amount, 0) desc
            rows between unbounded preceding and current row
        )                                                       as running_total_won_amount

    from users u
    left join user_roles r  on u.userroleid = r.user_role_id
    left join rep_opps o    on u.user_id    = o.ownerid
    left join rep_cases c   on u.user_id    = c.ownerid

)

select * from summary
