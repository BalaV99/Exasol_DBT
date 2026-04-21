{% snapshot accounts_snapshot %}

{{
    config(
        target_schema='snapshots',
        unique_key='account_id',
        strategy='timestamp',
        updated_at='lastmodifieddate'
    )
}}

select
    account_id,
    name,
    type,
    industry,
    annualrevenue,
    numberofemployees,
    ownership,
    rating,
    billingcity,
    billingstate,
    billingcountry,
    phone,
    website,
    ownerid,
    sla__c,
    active__c,
    customerpriority__c,
    lastmodifieddate

from {{ ref('stg_salesforce__account') }}
where isdeleted = false

{% endsnapshot %}
