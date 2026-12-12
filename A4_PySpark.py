# Set spark, faa_file and fortune_file in your notebook first.
from pyspark.sql import functions as F

strikes = spark.read.csv(faa_file, header=True, inferSchema=True,
                         encoding="ISO-8859-1", multiLine=True, escape='"')
print("Rows:", strikes.count(), "| Columns:", len(strikes.columns))
strikes.select("INCIDENT_MONTH", "AIRPORT_ID", "STATE", "HEIGHT").show(5)

strikes.select("HEIGHT").describe().show()

(strikes.groupBy("INCIDENT_MONTH")
    .count()
    .orderBy(F.desc("count"))
    .show(12))

strikes.createOrReplaceTempView("WildlifeStrikes")

results = spark.sql("""
    SELECT INCIDENT_MONTH, AIRPORT_ID, HEIGHT
    FROM WildlifeStrikes
    WHERE STATE = 'KS'
""")
results.show(5)
print("Rows returned:", results.count())

spark.sql("""
    SELECT AIRPORT_ID, COUNT(*) AS reported_strikes
    FROM WildlifeStrikes
    WHERE AIRPORT_ID IS NOT NULL AND AIRPORT_ID <> 'ZZZZ'
    GROUP BY AIRPORT_ID
    ORDER BY reported_strikes DESC, AIRPORT_ID
    LIMIT 5
""").show()

Fortune500_2 = spark.read.csv(fortune_file, header=True, encoding="ISO-8859-1")
Fortune500_2.printSchema()
Fortune500_2.createOrReplaceTempView("FortuneCompanies")

spark.sql("SELECT Company, RevenueMil FROM FortuneCompanies ORDER BY RevenueMil DESC").show(5)

spark.sql("""
    SELECT Company, CAST(RevenueMil AS BIGINT) AS revenue_mil
    FROM FortuneCompanies
    ORDER BY revenue_mil DESC
""").show(5)
