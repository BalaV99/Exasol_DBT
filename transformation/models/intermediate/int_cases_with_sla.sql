with cases as (

    select * from {{ ref('stg_salesforce__case') }}
    where isdeleted = false

),

case_history as (

    select * from {{ ref('stg_salesforce__case_history_2') }}
    where isdeleted = false

),

priority_config as (

    select * from {{ ref('case_priority_config') }}

),

case_age as (

    select
        c.case_id,
        c.casenumber,
        c.contactid,
        c.accountid,
        c.ownerid,
        c.productid,

        -- case details
        c.type,
        c.status,
        c.priority,
        c.origin,
        c.subject,
        c.reason,
        c.isclosed,
        c.isescalated,

        -- sla fields
        c.slastartdate,
        c.slaexitdate,
        c.slaviolation__c,
        {{ is_sla_breached('c.slaviolation__c') }}      as is_sla_breached,

        -- custom fields
        c.engineeringreqnumber__c,
        c.potentialliability__c,

        -- dates
        c.createddate,
        c.closeddate,
        c.lastmodifieddate,

        -- age calculations
        date_diff('hour', c.createddate,
            coalesce(c.closeddate, current_timestamp)
        )                                               as case_age_hours,

        date_diff('day', c.createddate,
            coalesce(c.closeddate, current_timestamp)
        )                                               as case_age_days,

        -- priority enrichment from seed
        p.priority_order,
        p.sla_hours                                     as target_sla_hours,
        p.is_high_priority,

        -- sla breach based on priority target
        case
            when date_diff('hour', c.createddate,
                coalesce(c.closeddate, current_timestamp)) > p.sla_hours
            then true
            else false
        end                                             as is_breached_by_target,

        -- window functions
        row_number() over (
            partition by c.accountid
            order by c.createddate desc
        )                                               as case_recency_rank,

        count(*) over (
            partition by c.accountid
        )                                               as total_cases_for_account,

        count(case when c.isescalated = true then 1 end) over (
            partition by c.accountid
        )                                               as escalated_cases_for_account

    from cases c
    left join priority_config p on c.priority = p.priority

)

select * from case_age
