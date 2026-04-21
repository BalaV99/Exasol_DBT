with contacts as (

    select * from {{ ref('stg_salesforce__contact') }}
    where isdeleted = false

),

accounts as (

    select
        account_id,
        name        as account_name,
        industry    as account_industry,
        type        as account_type,
        ownerid     as account_owner_id
    from {{ ref('stg_salesforce__account') }}
    where isdeleted = false

),

users as (

    select
        user_id,
        firstname || ' ' || lastname as owner_name
    from {{ ref('stg_salesforce__user') }}

),

enriched as (

    select
        -- surrogate key
        {{ dbt_utils.generate_surrogate_key(['c.contact_id', 'c.accountid']) }}
                                        as contact_account_key,

        -- keys
        c.contact_id,
        c.accountid,
        c.ownerid,
        c.reportstoid,

        -- contact details
        c.salutation,
        c.firstname,
        c.lastname,
        c.firstname || ' ' || c.lastname as full_name,
        c.title,
        c.department,
        c.email,
        c.phone,
        c.mobilephone,
        c.leadsource,
        c.level__c,
        c.languages__c,

        -- account enrichment
        a.account_name,
        a.account_industry,
        a.account_type,

        -- owner enrichment
        u.owner_name,

        -- engagement flags
        c.hasoptedoutofemail,
        c.donotcall,

        -- dates
        c.createddate,
        c.lastmodifieddate,
        c.lastactivitydate,

        -- window functions
        row_number() over (
            partition by c.accountid
            order by c.createddate
        )                               as contact_rank_in_account,

        count(*) over (
            partition by c.accountid
        )                               as total_contacts_in_account

    from contacts c
    left join accounts a on c.accountid = a.account_id
    left join users u    on c.ownerid   = u.user_id

)

select * from enriched
