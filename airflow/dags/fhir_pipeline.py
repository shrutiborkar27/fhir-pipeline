from airflow.decorators import dag, task
from airflow.providers.standard.operators.bash import BashOperator
import pendulum

@dag(
    schedule="@daily",
    start_date=pendulum.datetime(2026, 1, 1, tz="UTC"),
    catchup=False,
    default_args={"retries": 2},
    tags=["fhir"],
)
def fhir_pipeline():

    ingest = BashOperator(
        task_id="ingest_raw",
        bash_command="cd /usr/local/airflow && python ingestion/load_fhir.py",
    )

    dbt_run = BashOperator(
        task_id="dbt_run",
        bash_command="cd /usr/local/airflow/fhir_dbt && dbt run --profiles-dir .",
    )

    dbt_test = BashOperator(
        task_id="dbt_test",
        bash_command="cd /usr/local/airflow/fhir_dbt && dbt test --profiles-dir .",
    )

    ingest >> dbt_run >> dbt_test

fhir_pipeline()