with entries as (
    select f.value:resource as resource from
    {{source('raw','fhir_bundles')}}, lateral flatten (input => bundle:entry)f
    where f.value:resource:resourceType::string = 'Condition'
)

select
    resource:id::string                              as condition_id,
    resource:subject:reference::string               as patient_reference,
    resource:encounter:reference::string             as encounter_reference,
    resource:clinicalStatus:coding[0]:code::string   as condition_status,
    resource:code:text::string                       as condition_description,
    resource:code:coding[0]:code::string             as condition_code,
    resource:onsetDateTime::timestamp                as condition_onsetdate,
    resource:abatementDateTime::timestamp            as condition_resolveddate
from entries