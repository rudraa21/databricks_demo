-- Day 5 (PDF p.52): silver_orders_clean (expectations) and silver_order_items (explode).

-- Expectations: DROP rows without a customer, WARN (keep, but count) on unknown regions.
CREATE OR REFRESH STREAMING TABLE silver_orders_clean (
  CONSTRAINT has_customer EXPECT (customer_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT has_items    EXPECT (size(items) > 0) ON VIOLATION DROP ROW,
  CONSTRAINT known_region EXPECT (region IN ('NORTH', 'SOUTH', 'WEST', 'EAST'))
)
COMMENT 'Typed orders; rows without customer or items are dropped'
AS SELECT
  order_id,
  customer_id,
  CAST(order_ts AS TIMESTAMP) AS order_ts,
  to_date(order_ts) AS order_date,
  upper(trim(region)) AS region,
  items
FROM STREAM(bronze_orders);

-- One row per order line: explode(items), plus a computed line amount.
CREATE OR REFRESH STREAMING TABLE silver_order_items
COMMENT 'One row per order line (explode of items)'
AS SELECT
  order_id,
  customer_id,
  order_date,
  region,
  item.sku AS sku,
  item.qty AS qty,
  item.price AS price,
  item.qty * item.price AS line_amount
FROM (
  SELECT *, explode(items) AS item FROM STREAM(silver_orders_clean)
);
