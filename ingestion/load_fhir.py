import os
from dotenv import load_dotenv
import snowflake.connector

load_dotenv()

conn = snowflake.connector.connect(
    user=os.getenv("SNOWFLAKE_USER"),
    password=os.getenv("SNOWFLAKE_PASSWORD"),
    account=os.getenv("SNOWFLAKE_ACCOUNT"),
    warehouse=os.getenv("SNOWFLAKE_WAREHOUSE"),
    database=os.getenv("SNOWFLAKE_DATABASE"),
    schema=os.getenv("SNOWFLAKE_SCHEMA"),
)

cursor = conn.cursor()

try:
    local_pattern = os.getenv("FHIR_DATA_PATH", "/usr/local/airflow/synthea_output/*.json")
    stage_name = "@fhir_stage"

    # Clear the stage first so re-runs start clean
    print("Clearing stage...")
    cursor.execute(f"REMOVE {stage_name}")

    # Re-stage all files (OVERWRITE=TRUE is safe now, stage is empty)
    put_sql = f"PUT file://{local_pattern} {stage_name} AUTO_COMPRESS=TRUE OVERWRITE=TRUE"
    print("Staging files...")
    cursor.execute(put_sql)
    print(f"PUT done: {len(cursor.fetchall())} files processed")

    # Truncate + reload = idempotent (table always reflects current files exactly)
    print("Refreshing table...")
    cursor.execute("TRUNCATE TABLE fhir_bundles")

    copy_sql = """
        COPY INTO fhir_bundles (filename, bundle)
        FROM (SELECT METADATA$FILENAME, $1 FROM @fhir_stage)
        FILE_FORMAT = (FORMAT_NAME = json_ff)
        ON_ERROR = 'CONTINUE'
        FORCE = TRUE
    """
    print("Loading into table...")
    cursor.execute(copy_sql)
    print("COPY result:", cursor.fetchall())

finally:
    cursor.close()
    conn.close()