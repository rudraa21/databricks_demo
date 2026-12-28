# Day 5 (PDF p.54): the same ideas in Python.
# In production the clicks come from Event Hubs through its Kafka endpoint:
#     spark.readStream.format("kafka").options(**eh_options).load()
# For the classroom we read JSON files from the landing volume with Auto Loader instead,
# so the demo runs without an Event Hubs namespace. Everything downstream is identical.
from pyspark import pipelines as dp
from pyspark.sql import functions as F

LANDING = spark.conf.get("landing_root", "/Volumes/azure_databricks_de/day5_demo/landing/raw")


@dp.table(comment="Raw clickstream events (Auto Loader; Kafka/Event Hubs in production)")
def bronze_clicks():
    return (
        spark.readStream.format("cloudFiles")
        .option("cloudFiles.format", "json")
        .option("cloudFiles.schemaHints",
                "event_id BIGINT, session_id STRING, customer_id BIGINT, page STRING, event_ts STRING")
        .load(f"{LANDING}/clicks")
        .withColumn("ingested_at", F.current_timestamp())
    )


@dp.table(comment="Clicks with a session; events without session_id are dropped")
@dp.expect_or_drop("has_session", "session_id IS NOT NULL")
def silver_clicks():
    return (
        spark.readStream.table("bronze_clicks")
        .select(
            "event_id",
            "session_id",
            "customer_id",
            F.lower(F.trim("page")).alias("page"),
            F.col("event_ts").cast("timestamp").alias("event_ts"),
        )
    )


@dp.materialized_view(comment="Page views per page (gold)")
def gold_page_views():
    return spark.read.table("silver_clicks").groupBy("page").count().withColumnRenamed("count", "views")
