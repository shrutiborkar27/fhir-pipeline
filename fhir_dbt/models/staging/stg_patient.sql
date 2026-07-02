with entries as (
    select f.value:resource as resource
    from
     {{source('raw','fhir_bundles') }}, lateral flatten (input => bundle:entry)f
    where f.value:resource:resourceType::string = 'Patient'
)

select 
    resource:id::string                    as patient_id,
    resource:name[0]:given[0]::string      as first_name,
    resource:name[0]:family::string        as last_name,
    resource:gender::string                as gender,
    resource:birthDate::date               as birth_date,
    resource:address[0]:line[0]::string    as address,
    resource:address[0]:state::string      as state
from entries