
{{ config(materialized='incremental', unique_key='encounter_id', incremental_strategy='merge') }}
with encounter as (
    select * from {{ ref('stg_encounter')}}
)

select 
    encounter_id,
    status,
    encounter_class,
    encounter_type,
    reason,
    split_part(patient_reference,':',3) patient_id,
    split_part(organization_reference,'|',-1) org_id,
    split_part(practitioner_reference,'|',-1) provider_npi,
    start_time,
    end_time
from encounter
