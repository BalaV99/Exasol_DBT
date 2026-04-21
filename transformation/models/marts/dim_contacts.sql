with contacts as (

    select * from {{ ref('int_contacts_with_accounts') }}

)

select
    {{ dbt_utils.generate_surrogate_key(['contact_id']) }} as contact_key,

    contact_id,
    accountid,
    full_name,
    firstname,
    lastname,
    title,
    department,
    email,
    phone,
    mobilephone,
    leadsource,
    level__c        as contact_level,
    languages__c    as languages,
    account_name,
    account_industry,
    account_type,
    owner_name,
    hasoptedoutofemail,
    donotcall,
    contact_rank_in_account,
    total_contacts_in_account,
    createddate,
    lastmodifieddate

from contacts
