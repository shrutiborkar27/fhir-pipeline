with provider as (
    select * from {{ ref ('stg_practitioner')}}
),

deduped as (
    select *, row_number() over (partition by practitioner_npi order by practitioner_npi) as rn
    from provider 
)

select 
    practitioner_id as provider_id,
    practitioner_npi as provider_npi,
    first_name,
    last_name,
    gender,
    city,
    state
from deduped
where rn = 1