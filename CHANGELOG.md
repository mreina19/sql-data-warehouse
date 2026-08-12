## v1.0.0 Gold Layer Views & Data Catalog (12th August 2026)

- Added `ddl_gold.sql`, defining three business-ready views: `gold.dim_customers`, `gold.dim_products`, and `gold.fact_sales`
- Generated surrogate keys (`customer_key`, `product_key`) via `ROW_NUMBER()`
- `dim_customers` resolves gender using CRM as the primary source, falling back to ERP data when unavailable
- `dim_products` filters `crm_prd_info` down to the current version of each product (`prd_end_dt IS NULL`)
- `fact_sales` joins `crm_sales_details` to both dimensions via their surrogate keys
- Added `tests/quality_check_gold.sql` to validate surrogate key uniqueness and fact-to-dimension connectivity
- Added `docs/data_catalog.md`, documenting every column across the three gold layer views
- Added `docs/data_model.png`, illustrating the gold layer's star schema
- Updated `docs/data_flow.png` to include the gold layer, showing how each bronze/silver table feeds into `gold.fact_sales`, `gold.dim_customers`, and `gold.dim_products`
- Replaced `docs/integration_model.png` with `docs/data_integration.png`, adding category labels for each table
- Updated project structure

## v0.3.0 Silver Layer DDL, Load Procedure & Quality Checks (11th August 2026)

- Added `ddl_silver.sql`, defining the six `silver` schema tables, each with a `dwh_create_date` audit column
- Added `proc_load_silver.sql`, a stored procedure (`silver.load_silver`) that cleanses, standardizes, and loads data from `bronze` into `silver`
- Implemented data cleansing: trimming whitespace, deduplicating customer records, standardizing marital status/gender/product line/country values, and defaulting unmapped values to `n/a`
- Derived `cat_id` and reformatted `prd_key` in `crm_prd_info` to support joins with `erp_px_cat_g1v2` and `crm_sales_details`
- Derived `prd_end_dt` using `LEAD()` to infer product validity periods
- Converted `sls_order_dt`, `sls_ship_dt`, and `sls_due_dt` from raw integers to proper `DATE` values, with invalid dates set to `NULL`
- Recalculated `sls_sales` and `sls_price` where the original values were missing or inconsistent
- Added error handling (`TRY`/`CATCH`) and per-table load timing to the load procedure
- Added `tests/quality_check_silver.sql` to validate primary key integrity, whitespace, value ranges, and cross-field consistency across the silver layer
- Added `docs/data_flow.png` and `docs/integration_model.png` diagrams
- Updated project structure

## v0.2.0 Bronze Layer DDL & Load Procedure (8th August 2026)

- Added `ddl_bronze.sql`, defining the six `bronze` schema tables
- Added `proc_load_bronze.sql`, a stored procedure (`bronze.load_bronze`) that truncates and reloads all six bronze tables from their source CSV files via `BULK INSERT`
- Added error handling (`TRY`/`CATCH`) and per-table load timing to the load procedure
- Added row count and sample data verification queries for the bronze layer
- Updated project structure

## v0.1.0 Initial Setup (7th August 2026)

- Initial project structure (`docs/`, `scripts/`)
- Database initialization script (`init_database.sql`) creating `bronze`, `silver`, and `gold` schemas
- Data architecture diagram
