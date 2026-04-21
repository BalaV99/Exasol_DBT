with cases as (

    select * from {{ ref('int_cases_with_sla') }}

)

select
    -- surrogate key
    {{ dbt_utils.generate_surrogate_key(['case_id']) }}     as case_key,

    -- natural keys / FKs
    case_id,
    accountid                                               as account_id,
    contactid                                               as contact_id,
    ownerid                                                 as user_id,
    cast(createddate as date)                               as created_date_id,

    -- case details
    casenumber,
    type                                                    as case_type,
    status,
    priority,
    origin,
    subject,
    reason,
    isclosed,
    isescalated,

    -- sla
    slaviolation__c,
    is_sla_breached,
    is_breached_by_target,
    target_sla_hours,
    priority_order,
    is_high_priority,

    -- custom fields
    engineeringreqnumber__c,
    potentialliability__c,

    -- age metrics
    case_age_hours,
    case_age_days,

    -- dates
    createddate,
    closeddate,
    lastmodifieddate,
    slastartdate,
    slaexitdate,

    -- account-level window metrics
    case_recency_rank,
    total_cases_for_account,
    escalated_cases_for_account

from cases