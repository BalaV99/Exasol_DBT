with users as (

    select * from {{ ref('stg_salesforce__user') }}
    where isactive = true

),

roles as (

    select
        user_role_id,
        name as role_name,
        parentroleid
    from {{ ref('stg_salesforce__user_role') }}

)

select
    {{ dbt_utils.generate_surrogate_key(['u.user_id']) }} as user_key,

    u.user_id,
    u.firstname || ' ' || u.lastname as full_name,
    u.email,
    u.title,
    u.department,
    u.division,
    u.usertype,
    u.alias,
    u.isactive,
    u.userroleid,
    r.role_name,
    r.parentroleid,
    u.managerid,
    u.lastlogindate,
    u.createddate

from users u
left join roles r on u.userroleid = r.user_role_id
