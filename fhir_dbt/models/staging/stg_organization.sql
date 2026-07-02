
with entries as (
    select f.value:resource as resource from
    {{source('raw','fhir_bundles')}}, lateral flatten(input => bundle:entry) f
    where f.value:resource:resourceType::string = 'Organization'
)

select 
    resource:id::string as org_id,
    resource:name::string as org_name,
    resource:address[0]:line[0]::string as org_address,
    resource:address[0]:city::string as org_city,
    resource:address[0]:state::string as org_state
from entries