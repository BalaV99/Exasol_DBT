with products as (

    select * from {{ ref('stg_salesforce__product_2') }}
    where isdeleted = false
    and isactive = true

),

pricebook as (

    select
        product2id,
        min(unitprice) as min_unit_price,
        max(unitprice) as max_unit_price
    from {{ ref('stg_salesforce__pricebook_entry') }}
    where isdeleted = false
    and isactive = true
    group by product2id

)

select
    {{ dbt_utils.generate_surrogate_key(['p.product_id']) }} as product_key,

    p.product_id,
    p.name          as product_name,
    p.productcode   as product_code,
    p.family        as product_family,
    p.type          as product_type,
    p.description,
    p.stockkeepingunit as sku,
    p.quantityunitofmeasure as unit_of_measure,
    p.isactive,
    pb.min_unit_price,
    pb.max_unit_price,
    p.createddate,
    p.lastmodifieddate

from products p
left join pricebook pb on p.product_id = pb.product2id
