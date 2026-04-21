with opportunities as (

    select * from {{ ref('stg_salesforce__opportunity') }}
    where isdeleted = false

),

accounts as (

    select
        account_id,
        name as account_name,
        industry,
        type as account_type,
        annualrevenue,
        billingcountry
    from {{ ref('stg_salesforce__account') }}
    where isdeleted = false

),

users as (

    select
        user_id,
        firstname || ' ' || lastname as owner_name,
        department,
        title as owner_title
    from {{ ref('stg_salesforce__user') }}

),

stages as (

    select * from {{ ref('opportunity_stages') }}

),

lead_sources as (

    select * from {{ ref('lead_source_mapping') }}

),

enriched as (

    select
        -- keys
        o.opportunity_id,
        o.accountid,
        o.ownerid,
        o.campaignid,
        o.contactid,

        -- opportunity details
        o.name                                          as opportunity_name,
        o.stagename,
        o.type                                          as opportunity_type,
        o.leadsource,
        o.forecastcategory,
        o.forecastcategoryname,
        o.isclosed,
        o.iswon,

        -- financials
        o.amount,
        o.probability,
        o.expectedrevenue,
        {{ classify_deal_size('o.amount') }}            as deal_size_category,
        {{ safe_divide('o.amount', 'o.probability') }}  as implied_pipeline_value,

        -- dates
        o.createddate,
        o.closedate,
        o.laststagechangedate,
        date_diff('day', o.createddate, o.closedate)    as days_to_close,

        -- fiscal
        {{ fiscal_quarter('o.closedate') }}             as close_fiscal_quarter,

        -- stage enrichment from seed
        s.stage_order,
        s.is_won                                        as stage_is_won,
        s.probability_default,

        -- account enrichment
        a.account_name,
        a.industry                                      as account_industry,
        a.account_type,
        a.billingcountry,

        -- owner enrichment
        u.owner_name,
        u.department                                    as owner_department,

        -- lead source enrichment
        ls.source_category,
        ls.is_paid                                      as is_paid_source,
        ls.channel                                      as lead_channel,

        -- window functions
        row_number() over (
            partition by o.accountid
            order by o.createddate desc
        )                                               as opp_recency_rank,

        sum(o.amount) over (
            partition by o.accountid
        )                                               as total_account_pipeline,

        lag(o.stagename) over (
            partition by o.opportunity_id
            order by o.createddate
        )                                               as previous_stage

    from opportunities o
    left join accounts a      on o.accountid  = a.account_id
    left join users u         on o.ownerid    = u.user_id
    left join stages s        on o.stagename  = s.stage_name
    left join lead_sources ls on o.leadsource = ls.lead_source

)

select * from enriched
