with opportunities as (

    select * from {{ ref('int_opportunities_enriched') }}

),

history_summary as (

    select
        opportunityid,
        max(total_stage_changes)        as total_stage_changes,
        max(cumulative_days_elapsed)    as total_days_in_pipeline,
        sum(case when amount_delta > 0 then 1 else 0 end) as amount_increases,
        sum(case when amount_delta < 0 then 1 else 0 end) as amount_decreases,
        max(case when is_current_stage then stage_sequence end) as current_stage_sequence,
        min(createddate)                as first_stage_date
    from {{ ref('int_opportunity_history_pivoted') }}
    group by opportunityid

)

select
    -- surrogate key
    {{ dbt_utils.generate_surrogate_key(['o.opportunity_id']) }}    as opportunity_key,

    -- natural keys / FKs
    o.opportunity_id,
    o.accountid                                                      as account_id,
    o.ownerid                                                        as user_id,
    o.campaignid                                                     as campaign_id,
    o.contactid                                                      as contact_id,
    o.closedate                                                      as close_date_id,
    cast(o.createddate as date)                                      as created_date_id,

    -- opportunity details
    o.opportunity_name,
    o.stagename,
    o.opportunity_type,
    o.leadsource,
    o.forecastcategory,
    o.forecastcategoryname,
    o.isclosed,
    o.iswon,

    -- deal classification
    o.deal_size_category,
    o.stage_order,
    o.source_category,
    o.is_paid_source,
    o.lead_channel,

    -- financials
    o.amount,
    o.probability,
    o.expectedrevenue,
    o.implied_pipeline_value,
    o.total_account_pipeline,

    -- account context
    o.account_name,
    o.account_industry,
    o.account_type,
    o.billingcountry,

    -- owner context
    o.owner_name,
    o.owner_department,

    -- fiscal
    o.close_fiscal_quarter,

    -- dates
    o.createddate,
    o.closedate,
    o.laststagechangedate,
    o.days_to_close,

    -- history metrics (from pivoted intermediate)
    coalesce(h.total_stage_changes, 0)      as total_stage_changes,
    coalesce(h.total_days_in_pipeline, 0)   as total_days_in_pipeline,
    coalesce(h.amount_increases, 0)         as amount_increases,
    coalesce(h.amount_decreases, 0)         as amount_decreases,
    h.current_stage_sequence,

    -- window ranks (carried from intermediate)
    o.opp_recency_rank

from opportunities o
left join history_summary h on o.opportunity_id = h.opportunityid