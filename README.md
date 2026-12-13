# Olist Data Engineering & Data Warehouse Project

An end-to-end data engineering project using PySpark and SQL Server to transform Olist e-commerce data into structured datasets and a relational data warehouse.

## Project Architecture

- **Bronze:** Raw Olist CSV files.
- **Silver:** Cleaned and transformed Parquet datasets.
- **Gold:** Processed datasets prepared for analytics.
- **Staging:** SQL staging tables.
- **Data Warehouse:** Dimension tables and a fact table.
- **Data Quality:** SQL checks for nulls, duplicates, and data consistency.

## Technologies

- Python
- PySpark
- Apache Spark
- Parquet
- SQL Server
- SQL
- Jupyter Notebook
- Git and GitHub

## Data Warehouse

The warehouse contains customer, order, product, seller, and category dimensions, along with an order-items fact table.

### Entity Relationship Diagram

![ERD](docs/images/ERD.PNG)

### Monitoring Dashboard

![Grafana Dashboard](docs/images/grafana.PNG)

## Validation Results

| Metric | Result |
|---|---:|
| Fact table rows | 64,802 |
| Total sales | 7,842,660.89 |
| Total freight | 1,297,858.64 |

These are the previously reported local warehouse validation results.

## Repository Contents

- `notebooks/` — PySpark processing notebook
- `sql/` — Staging, dimensions, fact table, and data quality scripts
- `docs/images/` — ERD and Grafana screenshots

## Notes

Raw CSV and Parquet datasets are excluded from this repository. Running the project requires the source data and the appropriate Spark and SQL Server environments.