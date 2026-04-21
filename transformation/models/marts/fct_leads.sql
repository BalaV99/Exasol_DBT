with leads as (

    select * from {{ ref('int_leads_with_conversion') }}

)

select
    -- surrogate key
    {{ dbt_utils.generate_surrogate_key(['lead_id']) }}     as lead_key,

    -- natural keys / FKs
    lead_id,
    ownerid                                                 as user_id,
    convertedaccountid                                      as converted_account_id,
    convertedcontactid                                      as converted_contact_id,
    convertedopportunityid                                  as converted_opportunity_id,
    cast(createddate as date)                               as created_date_id,

    -- lead details
    lead_name,
    company,
    title,
    email,
    phone,
    industry,
    leadsource,
    status,
    rating,

    -- conversion
    isconverted,
    converteddate,
    days_to_convert,

    -- firmographics
    annualrevenue,
    numberofemployees,

    -- lead source enrichment
    source_category,
    is_paid_source,
    lead_channel,

    -- dates
    createddate,
    lastmodifieddate,
    lasttransferdate,

    -- window metrics
    lead_rank_in_company,
    total_leads_from_source,
    converted_leads_from_source,

    -- derived conversion rate per source (window-safe)
    {{ safe_divide('converted_leads_from_source', 'total_leads_from_source') }}
                                                            as source_conversion_rate

from leads