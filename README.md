# FHIR Healthcare Data Pipeline

An end-to-end data pipeline that ingests synthetic FHIR healthcare data, transforms it into an analytics-ready star schema, and serves it via a Power BI dashboard. Built with Python, Snowflake, dbt, and Airflow.

## Architecture

![Pipeline architecture](images/fhir_pipeline_architecture.svg)

## Stack

- **Data Source**: Synthea (synthetic FHIR patient data)
- **Cloud Warehouse**: Snowflake
- **Transformation**: dbt (6 staging models, 4 dimensions, 3 facts)
- **Orchestration**: Apache Airflow
- **BI**: Power BI
- **Languages**: Python, SQL, YAML

## How to Run

### Prerequisites
- Python 3.12
- Docker Desktop (with WSL2 on Windows)
- A Snowflake account
- Astronomer CLI (for Airflow)

### 1. Clone and set up the environment
```bash
git clone https://github.com/shrutiborkar27/fhir-pipeline.git
cd fhir-pipeline
py -3.12 -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

### 2. Generate synthetic data
```bash
git clone https://github.com/synthetichealth/synthea.git
cd synthea
.\run_synthea.bat -p 200

Copy the output from `synthea/output/fhir/` into `synthea_output/`.
```
### 3. Set up Snowflake
Run `sql/01_setup.sql` in a Snowflake worksheet to create the warehouse,
database, schemas, file format, stage, and raw table.

### 4. Configure credentials
Create a `.env` file with your Snowflake connection details:

SNOWFLAKE_ACCOUNT=your_account
SNOWFLAKE_USER=your_user
SNOWFLAKE_PASSWORD=your_password
SNOWFLAKE_WAREHOUSE=fhir_wh
SNOWFLAKE_DATABASE=fhir_db
SNOWFLAKE_SCHEMA=raw

Copy your dbt `profiles.yml` into the `fhir_dbt/` folder.

### 5. Run the pipeline via Airflow
```bash
cd airflow
astro dev start
```
Open http://localhost:8080, then trigger the `fhir_pipeline` DAG.
This runs: ingest raw FHIR → dbt build (staging → marts) → data-quality tests.

### 6. View the dashboard
Connect Power BI to Snowflake (`fhir_db.dbt_dev`) and open the dashboard,
or view the screenshot above.

## Design Decisions

- **Data Model**: Star schema — 3 facts (fact_encounter, fact_claim, fact_condition), 4 dimensions (dim_patient, dim_provider, dim_organization, dim_date)
- **Landed raw FHIR as VARIANT** so reprocessing never requires re-ingestion.
- **Made ingestion idempotent** (truncate-reload) so scheduled re-runs are safe.
- **Used dbt merge-incremental** on facts rather than Streams/Tasks, since Airflow already orchestrates.
- **Deduped dimensions** with ROW_NUMBER to handle source-data overlaps.
- **Carried SPLIT_PART** logic into facts because references use two formats (pipe vs URN).

## Dashboard

![Power BI dashboard](images/dashboard.PNG)
