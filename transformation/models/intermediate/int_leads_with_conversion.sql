with leads as (
 
    select * from {{ ref('stg_salesforce__lead') }}
    where isdeleted = false
 
),
 
lead_sources as (
 
    select * from {{ ref('lead_source_mapping') }}
 
),
 
enriched as (
 
    select
        l.lead_id,
        l.ownerid,
        l.convertedaccountid,
        l.convertedcontactid,
        l.convertedopportunityid,
 
        l.firstname || ' ' || l.lastname as lead_name,
        l.company,
        l.title,
        l.email,
        l.phone,
        l.industry,
        l.leadsource,
        l.status,
        l.rating,
        l.isconverted,
        l.converteddate,
 
        case
            when l.isconverted = true and l.converteddate is not null
            then date_diff('day', l.createddate::date, l.converteddate::date)
        end as days_to_convert,
 
        l.annualrevenue,
        l.numberofemployees,
 
        ls.source_category,
        ls.is_paid as is_paid_source,
        ls.channel as lead_channel,
 
        l.createddate,
        l.lastmodifieddate,
        l.lasttransferdate,
 
        row_number() over (
            partition by l.company
            order by l.createddate
        ) as lead_rank_in_company,
 
        count(*) over (
            partition by l.leadsource
        ) as total_leads_from_source,
 
        count(case when l.isconverted = true then 1 end) over (
            partition by l.leadsource
        ) as converted_leads_from_source
 
    from leads l
    left join lead_sources ls on l.leadsource = ls.lead_source
 
)
 
select * from enriched
 