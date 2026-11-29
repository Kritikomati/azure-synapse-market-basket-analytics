# Instacart Market Basket Analytics | Azure Synapse

## Overview
Data engineering bootcamp project using the Instacart grocery dataset to explore order volume and product, aisle and department performance. The project report describes an Azure medallion pipeline; this repository contains the serverless SQL implementation, sample data and a text-only project summary.

## Architecture
```mermaid
flowchart LR
    A[SQL Server and REST API] --> B[Azure Data Factory]
    B --> C[Bronze CSV]
    C --> D[Silver Parquet]
    D --> E[Synapse Serverless SQL]
    E --> F[Power BI]
```

## Technology stack
| Technology | Role |
|---|---|
| Azure Data Factory | Ingestion and transformation orchestration |
| ADLS Gen2 | Bronze and Silver storage |
| Azure Key Vault and Managed Identity | Credential management and authentication |
| Azure Synapse Serverless SQL | Gold analytical views |
| SQL Server | Source database |
| Power BI | Reporting |

## Implementation
- Bronze: source ingestion using ADF Copy Activity, as documented in the original report.
- Silver: null and zero key filtering, deduplication and Parquet output using ADF Mapping Data Flows; the report describes SCD Type 1 for products and Type 2 for departments.
- Gold: the included SQL creates an external data source and `Gold.FactSales`, using `OPENROWSET`, CTEs, `ROW_NUMBER` and joins across five source tables. It also includes row-count validation queries.
- Reporting: the original report describes Power BI analysis of orders, items and product categories.

## Repository structure
- `sql/`: sanitized Synapse SQL script.
- `datasets/`: reference tables and a subset of orders and matching order-product records.
- `documentation/`: text-only project summary, replacing the original screenshot-based report for privacy.

## Getting started
1. Obtain the original Instacart dataset from [Kaggle](https://www.kaggle.com/c/instacart-market-basket-analysis/data) under its applicable terms.
2. Configure Azure storage, ADF and Synapse Serverless SQL with appropriate managed identity permissions.
3. Prepare Silver Parquet files in the paths expected by the SQL script.
4. Replace the storage-account and password placeholders locally. Do not commit real secrets.
5. Run the SQL sections in order, switching from master to InstacartGoldDB as indicated, and validate row counts.

## Scope and limitations
The sample data is not the full dataset and will not reproduce full-data dashboard totals. ADF pipeline exports, Power BI files and the three additional summary view definitions described in the original report are not included in the supplied source files. The SQL has not been executed as part of this packaging review.

## Author
Kriti Komati — Data Engineering Bootcamp Project
