with patients as (
    select * from {{ ref('stg_patient')}}
),

deduped as (
    select *, row_number() over (partition by patient_id order by patient_id) as rn
    from patients
)

select 
    patient_id,
    first_name,
    last_name,
    gender,
    birth_date,
    address,
    state
from deduped
where rn = 1
