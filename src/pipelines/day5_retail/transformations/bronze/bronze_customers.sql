-- Day 5 (PDF p.53): Bronze - incremental file ingest, Auto Loader underneath.
-- Each new JSON file in the landing folder is read exactly once.
CREATE OR REFRESH STREAMING TABLE bronze_customers
COMMENT 'Raw customer records from the landing volume (Auto Loader)'
AS SELECT
  *,
  _metadata.file_path AS source_file,
  current_timestamp() AS ingested_at
FROM STREAM read_files(
  '/Volumes/azure_databricks_de/day5_demo/landing/raw/customers',
  format => 'json',
  schemaHints => 'customer_id BIGINT, name STRING, city STRING, region STRING, updated_at STRING'
);
