{{ config(materialized='incremental', unique_key='condition_id', incremental_strategy='merge') }}

with condition as (
    select * from {{ ref('stg_condition') }}
)
select  
    condition_id,
    split_part(patient_reference,':',3) patient_id,
    split_part(encounter_reference,':',3) encounter_id,
    condition_status,
    condition_description,
    condition_code,
    condition_onsetdate,
    condition_resolveddate
from condition