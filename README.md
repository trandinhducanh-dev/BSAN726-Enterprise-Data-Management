# BSAN 726 | Enterprise Data Management

**Anh Tran · University of Kansas · MS in Business Analytics & AI**

How can three sales managers report $5,400 more than their company earned? I traced the difference to three purchases that each involved two employees. This repository collects my work on sales reporting, data warehouses, trade networks and company rankings.

[Read my four reflection articles](REPLACE_WITH_REFLECTION_LINK)

## Try the sales example

Open [demo.sql](demo.sql) in a SQLite editor and run the entire statement. It uses fictional purchases and requires no setup or external files.

| Calculation | Result | What happened |
| --- | ---: | --- |
| Sum after joining purchases to employees | $280 | Two employees helped with one $80 purchase. |
| Sum distinct prices | $120 | Two different purchases had the same $80 price. |
| Count each sale ID once | $200 | Both $80 purchases and the $40 purchase are counted once. |

## Explore the coursework

| Files | What to look for |
| --- | --- |
| [sales_audit.sql](sales_audit.sql) · [region_audit.sql](region_audit.sql) | Compare revenue by sale and by employee contact. Check which regional totals change after cleaning labels. |
| [A3_Oracle.sql](A3_Oracle.sql) | Define relational tables, investigate duplicate sales and audit data quality. |
| [A4_Warehouse.sql](A4_Warehouse.sql) | Build a sales warehouse and reconcile source and warehouse totals. |
| [A4_Neo4j.cypher](A4_Neo4j.cypher) · [A4_Trade.sql](A4_Trade.sql) | Compare graph traversal with SQL joins to identify shared trading partners. |
| [A4_PySpark.py](A4_PySpark.py) · [A4_Spark.sql](A4_Spark.sql) | Explore wildlife reports and see how sorting revenue as text changes a company ranking. |

## Running the scripts

- **Oracle** — Run individual sections in a separate practice schema. The assignment scripts create tables and change records. The audits need populated purchase tables. Preserve the original customer labels for the warehouse comparison.
- **Neo4j** — Run the import once in an empty graph. Repeating it can duplicate trade relationships. The relational trade query requires separate COUNTRY and TRADE tables.
- **Spark** — Set up a Spark session named `spark` and supply the CSV paths `faa_file` and `fortune_file`. Run the Python code before the SQL queries in the same session.

The course database and input files are not included. The standalone demo uses invented data. I used ChatGPT to recover and organize my coursework and develop the demo and audit examples.
