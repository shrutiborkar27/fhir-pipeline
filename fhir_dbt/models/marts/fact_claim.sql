
{{ config(materialized='incremental', unique_key='claim_id', incremental_strategy='merge') }}

with claim as (
    select * from {{ref ('stg_claim')}}
)

select 
    claim_id,
    split_part(patient_reference,':',3) patient_id,
    split_part(encounter_reference,':',3) encounter_id,
    claim_type,
    claim_total,
    claim_currency,
    claim_start_date,
    claim_end_date
from claim