# Project implementation summary

Based on the original Instacart Market Basket Analysis bootcamp report (April 2026).

## Business context
Analyze grocery order and item volumes by product, aisle and department using anonymized Instacart order data.

## Pipeline design
The report describes SQL Server and REST API sources, ADF Copy Activities landing CSV in Bronze, event-triggered Mapping Data Flows producing Silver Parquet, and Synapse Serverless SQL views for Power BI. It describes Azure Key Vault and managed identity for authentication, scheduled ingestion and a master pipeline with sequential success dependencies.

## Data quality
The report describes null and zero primary-key filtering, deduplication, row-count comparisons, product column cleanup, SCD Type 1 for products and SCD Type 2 for departments. The supplied Gold SQL independently deduplicates orders, order-product pairs and products before joining aisle and department reference data.

## Analytics
The report describes department and aisle comparisons, top products and order/item counts. The included SQL exposes order ID, product name, aisle and department through Gold.FactSales. Dashboard files and ADF exports were not supplied.

This summary intentionally omits original screenshots, environment identifiers and credentials. It is not an independent verification of the reported deployment.
