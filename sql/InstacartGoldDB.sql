-- Replace placeholders locally before running. Never commit real credentials.
-- ══════════════════════════════════════════
-- Step 1: Run in MASTER database first
-- ══════════════════════════════════════════
CREATE DATABASE InstacartGoldDB;

-- ══════════════════════════════════════════
-- Step 2: Switch to InstacartGoldDB
-- Run these one at a time
-- ══════════════════════════════════════════

CREATE MASTER KEY ENCRYPTION BY PASSWORD = '<REPLACE_WITH_STRONG_PASSWORD>';

CREATE DATABASE SCOPED CREDENTIAL SynapseIdentity
WITH IDENTITY = 'Managed Identity';

CREATE EXTERNAL DATA SOURCE InstacartSilver
WITH (
    LOCATION = 'https://<storage-account>.dfs.core.windows.net/instacart-data/',
    CREDENTIAL = SynapseIdentity
);

-- ══════════════════════════════════════════
-- Step 3: Test connection to silver files
-- ══════════════════════════════════════════
SELECT TOP 10 *
FROM OPENROWSET(
    BULK 'silver/products/*.parquet',
    DATA_SOURCE = 'InstacartSilver',
    FORMAT = 'PARQUET'
) AS [rows];

-- ══════════════════════════════════════════
-- Step 4: Create Gold schema
-- ══════════════════════════════════════════
CREATE SCHEMA Gold;

DROP VIEW IF EXISTS Gold.FactSales;
-- ══════════════════════════════════════════
-- Step 5: Create Gold.FactSales view
-- ══════════════════════════════════════════
CREATE VIEW Gold.FactSales AS
WITH CleanOrders AS (
    SELECT order_id FROM (
        SELECT order_id,
        ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY (SELECT NULL)) as rn
        FROM OPENROWSET(
            BULK 'silver/orders/*.parquet',
            DATA_SOURCE = 'InstacartSilver',
            FORMAT = 'PARQUET'
        ) AS o
    ) t WHERE rn = 1
),
CleanOrderProducts AS (
    SELECT order_id, product_id FROM (
        SELECT order_id, product_id,
        ROW_NUMBER() OVER (PARTITION BY order_id, product_id ORDER BY (SELECT NULL)) as rn
        FROM OPENROWSET(
            BULK 'silver/order_products/*.parquet',
            DATA_SOURCE = 'InstacartSilver',
            FORMAT = 'PARQUET'
        ) AS op
    ) t WHERE rn = 1
),
CleanProducts AS (
    SELECT product_id, product_name, aisle_id, department_id FROM (
        SELECT product_id, product_name, aisle_id, department_id,
        ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY (SELECT NULL)) as rn
        FROM OPENROWSET(
            BULK 'silver/products/*.parquet',
            DATA_SOURCE = 'InstacartSilver',
            FORMAT = 'PARQUET'
        ) AS p
    ) t WHERE rn = 1
)
SELECT
    co.order_id,
    cp.product_name,
    a.aisle,
    d.department
FROM CleanOrderProducts cop
JOIN CleanOrders co ON cop.order_id = co.order_id
JOIN CleanProducts cp ON cop.product_id = cp.product_id
JOIN OPENROWSET(
    BULK 'silver/aisles/*.parquet',
    DATA_SOURCE = 'InstacartSilver',
    FORMAT = 'PARQUET'
) AS a ON cp.aisle_id = a.aisle_id
JOIN OPENROWSET(
    BULK 'silver/departments/*.parquet',
    DATA_SOURCE = 'InstacartSilver',
    FORMAT = 'PARQUET'
) AS d ON cp.department_id = d.department_id;

-- ══════════════════════════════════════════
-- Step 6: Verify row count
-- ══════════════════════════════════════════
SELECT COUNT(*) as FinalGoldCount FROM Gold.FactSales;

-- ══════════════════════════════════════════
-- Step 7: Check individual silver tables
-- ══════════════════════════════════════════
SELECT 'Orders' as TableName, COUNT(*) as RowCnt
FROM OPENROWSET(
    BULK 'silver/orders/*.parquet',
    DATA_SOURCE = 'InstacartSilver',
    FORMAT = 'PARQUET'
) AS o
UNION ALL
SELECT 'Order_Products', COUNT(*)
FROM OPENROWSET(
    BULK 'silver/order_products/*.parquet',
    DATA_SOURCE = 'InstacartSilver',
    FORMAT = 'PARQUET'
) AS op
UNION ALL
SELECT 'Products', COUNT(*)
FROM OPENROWSET(
    BULK 'silver/products/*.parquet',
    DATA_SOURCE = 'InstacartSilver',
    FORMAT = 'PARQUET'
) AS p
UNION ALL
SELECT 'Aisles', COUNT(*)
FROM OPENROWSET(
    BULK 'silver/aisles/*.parquet',
    DATA_SOURCE = 'InstacartSilver',
    FORMAT = 'PARQUET'
) AS a
UNION ALL
SELECT 'Departments', COUNT(*)
FROM OPENROWSET(
    BULK 'silver/departments/*.parquet',
    DATA_SOURCE = 'InstacartSilver',
    FORMAT = 'PARQUET'
) AS d;
