
with organization as (
    select * from {{ ref('stg_organization')}}
),

deduped as (
    select *,
           row_number() over (partition by org_id order by org_id) as rn
    from organization
)
select 
    org_id,
    org_name,
    org_address,
    org_city,
    org_state
from deduped
where rn =1
