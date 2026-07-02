with entries as (
    select f.value:resource as resource 
    from
    {{source('raw','fhir_bundles') }}, lateral flatten (input => bundle:entry) f
    where f.value:resource:resourceType::string = 'Encounter'
)

select 
    resource:id::string                                     as encounter_id,
    resource:status::string                                 as status,
    resource:class:code::string                             as encounter_class,
    resource:type[0]:text::string                           as encounter_type,
    resource:reasonCode[0]:coding[0]:display::string        as reason,
    resource:subject:reference::string                      as patient_reference,
    resource:serviceProvider:reference::string              as organization_reference,
    resource:participant[0]:individual:reference::string    as practitioner_reference,
    resource:period:start::timestamp                        as start_time,
    resource:period:end::timestamp                          as end_time

from entries 

