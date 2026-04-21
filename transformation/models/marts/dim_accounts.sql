with accounts as (

    select * from {{ ref('stg_salesforce__account') }}
    where isdeleted = false

)

select
    {{ dbt_utils.generate_surrogate_key(['account_id']) }} as account_key,

    account_id,
    name            as account_name,
    type            as account_type,
    industry,
    rating,
    ownership,
    annualrevenue,
    numberofemployees,
    website,
    phone,
    billingcity,
    billingstate,
    billingcountry,
    accountsource,
    sla__c          as sla_tier,
    active__c       as is_active,
    customerpriority__c as customer_priority,
    ownerid,
    createddate,
    lastmodifieddate

from accounts
