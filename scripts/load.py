import os
from pathlib import Path

from google.api_core.exceptions import NotFound
from google.cloud import bigquery

PROJECT = os.environ["GCP_PROJECT"]
DATASET = os.environ["BQ_RAW_DATASET"]
DATA_DIR = Path(os.environ["DATA_DIR"])
FILES = dict(pair.split(":") for pair in os.environ["LOAD_FILES"].split(",") if pair)


def build_config(client, table_id):
    config = bigquery.LoadJobConfig(
        source_format=bigquery.SourceFormat.CSV,
        skip_leading_rows=1,
        allow_quoted_newlines=True,   # review comments contain line breaks
        write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,  # safe to rerun
    )
    try:
        config.schema = client.get_table(table_id).schema   # keep the current types
        config.autodetect = False
    except NotFound:
        config.autodetect = True                            # first load of a new table
    return config

def main():
    client = bigquery.Client(project=PROJECT)

    for filename, table in FILES.items():
        table_id = f"{PROJECT}.{DATASET}.{table}"
        config = build_config(client, table_id)
        with open(DATA_DIR / filename, "rb") as f:
            job = client.load_table_from_file(f, table_id, job_config=config)
        job.result()   
        print(f"Loaded {filename} -> {table_id} ({job.output_rows} rows)")


if __name__ == "__main__":
    main()