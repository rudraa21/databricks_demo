-- Day 5 (PDF p.52): gold_customer_orders, a materialized view joining orders to the
-- CURRENT version of each customer (SCD2 rows with __END_AT IS NULL).
CREATE OR REFRESH MATERIALIZED VIEW gold_customer_orders
COMMENT 'Orders and revenue per customer, with current city'
AS SELECT
  c.customer_id,
  c.name,
  c.city,
  c.region,
  COUNT(DISTINCT i.order_id) AS order_count,
  CAST(COALESCE(SUM(i.line_amount), 0) AS DECIMAL(18, 2)) AS revenue
FROM silver_customers c
LEFT JOIN silver_order_items i
  ON i.customer_id = c.customer_id
WHERE c.__END_AT IS NULL
GROUP BY ALL;
