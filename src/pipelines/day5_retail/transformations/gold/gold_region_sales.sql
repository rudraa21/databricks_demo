-- Day 5: gold_region_sales feeds the job's For each task (one iteration per region).
-- Extra change in my branch code.
CREATE OR REFRESH MATERIALIZED VIEW gold_region_sales
COMMENT 'Orders, units and revenue per region and day'
AS SELECT
  region,
  order_date,
  COUNT(DISTINCT order_id) AS orders,
  SUM(qty) AS units,
  CAST(SUM(line_amount) AS DECIMAL(18, 2)) AS revenue
FROM silver_order_items
GROUP BY ALL;
