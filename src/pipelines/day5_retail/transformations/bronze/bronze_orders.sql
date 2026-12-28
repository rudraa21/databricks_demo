-- Day 5 (PDF p.52): Bronze orders with a nested items array, via Auto Loader.
CREATE OR REFRESH STREAMING TABLE bronze_orders
COMMENT 'Raw orders with nested items from the landing volume (Auto Loader)'
AS SELECT
  *,
  _metadata.file_path AS source_file,
  current_timestamp() AS ingested_at
FROM STREAM read_files(
  '/Volumes/azure_databricks_de/day5_demo/landing/raw/orders',
  format => 'json',
  schemaHints => 'order_id BIGINT, customer_id BIGINT, order_ts STRING, region STRING, items ARRAY<STRUCT<sku: STRING, qty: INT, price: DOUBLE>>'
);
