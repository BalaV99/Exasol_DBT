{% snapshot opportunities_snapshot %}

{{
    config(
        target_schema='snapshots',
        unique_key='opportunity_id',
        strategy='check',
        check_cols=['stagename', 'amount', 'probability', 'closedate', 'forecastcategory', 'isclosed', 'iswon']
    )
}}

select
    opportunity_id,
    accountid,
    name,
    stagename,
    amount,
    probability,
    expectedrevenue,
    closedate,
    type,
    leadsource,
    isclosed,
    iswon,
    forecastcategory,
    forecastcategoryname,
    campaignid,
    ownerid,
    createddate,
    lastmodifieddate

from {{ ref('stg_salesforce__opportunity') }}
where isdeleted = false

{% endsnapshot %}
