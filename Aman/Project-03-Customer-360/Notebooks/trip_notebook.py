# Databricks notebook source
# MAGIC %md
# MAGIC # **TRIP RECORD NOTEBOOK**

# COMMAND ----------

from pyspark.sql.functions import *

# COMMAND ----------

container_path = "abfss://triprecord@amandemoinput.dfs.core.windows.net/"
dbutils.fs.ls(container_path)

# COMMAND ----------

# MAGIC %md
# MAGIC Load all the files and read the data

# COMMAND ----------

df = spark.read.format("parquet").load(container_path)
display(df.head(10))

# COMMAND ----------

# MAGIC %md
# MAGIC review the available year and month 

# COMMAND ----------

display(df.select(year(col("tpep_pickup_datetime"))).distinct())
display(df.select(month(col("tpep_pickup_datetime"))).distinct())

# COMMAND ----------

df.select(year(col("tpep_dropoff_datetime"))).distinct().show(10)
df.select(month(col("tpep_dropoff_datetime"))).distinct().show(10)

# COMMAND ----------

# MAGIC %md 
# MAGIC make the dataframe partition by year and month 

# COMMAND ----------

df_partition = df.withColumn("pickup_year",year(col("tpep_pickup_datetime")))\
                    .withColumn("pickup_month",month(col("tpep_pickup_datetime")))
display(df_partition.select("pickup_year","pickup_month").limit(20))

# COMMAND ----------

# MAGIC %md
# MAGIC load the data to adlsgen2 as delta format 

# COMMAND ----------

delta_path = "abfss://triprecord@amandemoinput.dfs.core.windows.net/delta_table"
df_partition.write.format("delta")\
    .mode("overwrite")\
    .partitionBy("pickup_year","pickup_month")\
    .option("overwriteSchema", "true")\
    .save(delta_path)

# COMMAND ----------

display(spark.read.format("delta").load(f"{delta_path}/pickup_year=2023/pickup_month=12").limit(10))