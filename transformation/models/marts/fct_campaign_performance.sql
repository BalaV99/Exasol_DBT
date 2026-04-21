with campaigns as (

    select * from {{ ref('int_campaign_performance') }}

)

select
    -- surrogate key
    {{ dbt_utils.generate_surrogate_key(['campaign_id']) }}     as campaign_key,

    -- natural keys / FKs
    campaign_id,
    ownerid                                                     as user_id,
    parentid                                                    as parent_campaign_id,
    cast(createddate as date)                                   as created_date_id,
    startdate                                                   as start_date_id,
    enddate                                                     as end_date_id,

    -- campaign details
    campaign_name,
    campaign_type,
    status,
    isactive,

    -- duration
    campaign_duration_days,

    -- financials
    budgetedcost,
    actualcost,
    expectedrevenue,
    amountallopportunities,
    amountwonopportunities,

    -- roi metrics
    campaign_roi,
    cost_per_lead,
    cost_per_conversion,

    -- volume metrics
    numbersent,
    numberofleads,
    numberofconvertedleads,
    numberofcontacts,
    numberofresponses,
    numberofopportunities,
    numberofwonopportunities,

    -- rate metrics
    response_rate,
    lead_conversion_rate,
    opportunity_win_rate,

    -- hierarchy rollups
    hierarchyamountwonopportunities,
    hierarchynumberofleads,
    hierarchynumberofwonopportunities,

    -- spend share
    total_marketing_spend,
    pct_of_total_spend,

    -- dates
    createddate,
    lastmodifieddate,
    startdate,
    enddate,

    -- rank
    campaign_revenue_rank

from campaigns