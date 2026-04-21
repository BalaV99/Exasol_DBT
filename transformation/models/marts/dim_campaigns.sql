with campaigns as (

    select * from {{ ref('stg_salesforce__campaign') }}
    where isdeleted = false

)

select
    {{ dbt_utils.generate_surrogate_key(['campaign_id']) }} as campaign_key,

    campaign_id,
    name        as campaign_name,
    type        as campaign_type,
    status      as campaign_status,
    isactive,
    parentid,
    startdate,
    enddate,
    budgetedcost,
    actualcost,
    expectedrevenue,
    numbersent,
    ownerid,
    createddate,
    lastmodifieddate

from campaigns
