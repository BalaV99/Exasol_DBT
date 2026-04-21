with campaigns as (

    select * from {{ ref('stg_salesforce__campaign') }}
    where isdeleted = false

),

leads as (

    select
        lead_id,
        leadsource,
        isconverted,
        createddate
    from {{ ref('stg_salesforce__lead') }}
    where isdeleted = false

),

performance as (

    select
        -- keys
        c.campaign_id,
        c.ownerid,
        c.parentid,

        -- campaign details
        c.name                                              as campaign_name,
        c.type                                              as campaign_type,
        c.status,
        c.isactive,
        c.startdate,
        c.enddate,

        -- date duration
        date_diff('day', c.startdate, c.enddate)            as campaign_duration_days,

        -- financials
        c.budgetedcost,
        c.actualcost,
        c.expectedrevenue,
        c.amountallopportunities,
        c.amountwonopportunities,

        -- ROI calculations using macro
        {{ safe_divide('c.amountwonopportunities - c.actualcost', 'c.actualcost') }}
                                                            as campaign_roi,
        {{ safe_divide('c.actualcost', 'c.numberofleads') }}
                                                            as cost_per_lead,
        {{ safe_divide('c.actualcost', 'c.numberofconvertedleads') }}
                                                            as cost_per_conversion,

        -- response metrics
        c.numbersent,
        c.numberofleads,
        c.numberofconvertedleads,
        c.numberofcontacts,
        c.numberofresponses,
        c.numberofopportunities,
        c.numberofwonopportunities,

        {{ safe_divide('c.numberofresponses', 'c.numbersent') }}
                                                            as response_rate,
        {{ safe_divide('c.numberofconvertedleads', 'c.numberofleads') }}
                                                            as lead_conversion_rate,
        {{ safe_divide('c.numberofwonopportunities', 'c.numberofopportunities') }}
                                                            as opportunity_win_rate,

        -- hierarchy rollups
        c.hierarchyamountwonopportunities,
        c.hierarchynumberofleads,
        c.hierarchynumberofwonopportunities,

        -- dates
        c.createddate,
        c.lastmodifieddate,

        -- window functions
        row_number() over (
            order by c.amountwonopportunities desc nulls last
        )                                                   as campaign_revenue_rank,

        sum(c.actualcost) over ()                           as total_marketing_spend,

        {{ safe_divide('c.actualcost',
            'sum(c.actualcost) over ()'
        ) }}                                                as pct_of_total_spend

    from campaigns c

)

select * from performance
