with entries as (
    select f.value:resource as resource from
    {{source ('raw','fhir_bundles')}}, lateral flatten (input => bundle:entry) f
    where f.value:resource:resourceType::string = 'Practitioner'
)

select
    resource:id::string                          as practitioner_id,
    resource:identifier[0]:value::string         as practitioner_npi,
    resource:name[0]:family::string              as last_name,
    resource:name[0]:given[0]::string            as first_name,
    resource:gender::string                      as gender,
    resource:address[0]:city::string             as city,
    resource:address[0]:state::string            as state
from entries