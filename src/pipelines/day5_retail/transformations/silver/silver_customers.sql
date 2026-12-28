-- Day 5 (PDF p.53): Silver - typed and checked, then full history as SCD type 2.

-- Typed and checked: a NULL customer_id stops the whole update (FAIL UPDATE).
CREATE OR REFRESH STREAMING TABLE silver_customers_clean (
  CONSTRAINT valid_id EXPECT (customer_id IS NOT NULL) ON VIOLATION FAIL UPDATE
)
COMMENT 'Typed customer changes; pipeline fails on a missing customer_id'
AS SELECT
  customer_id,
  trim(name) AS name,
  initcap(trim(city)) AS city,
  upper(trim(region)) AS region,
  CAST(updated_at AS TIMESTAMP) AS updated_at
FROM STREAM(bronze_customers);

-- Full history: one row per version, with __START_AT / __END_AT added automatically.
CREATE OR REFRESH STREAMING TABLE silver_customers
COMMENT 'Customer dimension, SCD type 2 (AUTO CDC). Current rows have __END_AT IS NULL';

CREATE FLOW customers_scd2 AS AUTO CDC INTO silver_customers
FROM STREAM(silver_customers_clean)
KEYS (customer_id)
SEQUENCE BY updated_at
STORED AS SCD TYPE 2;
