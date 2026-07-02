with entries as (
    select f.value:resource as resource
    from
    {{source('raw','fhir_bundles')}}, lateral flatten(input => bundle:entry)f
    where f.value:resource:resourceType::string = 'Claim'
)

select
    resource:id::string                                as claim_id,
    resource:patient:reference::string                 as patient_reference,
    resource:item[0]:encounter[0]:reference::string    as encounter_reference,
    resource:type:coding[0]:code::string               as claim_type,
    resource:total:value::float                        as claim_total,
    resource:total:currency::string                    as claim_currency,
    resource:billablePeriod:start::timestamp           as claim_start_date,
    resource:billablePeriod:end::timestamp             as claim_end_date,
    

from entries
