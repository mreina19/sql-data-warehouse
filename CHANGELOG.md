## v0.2.0 Bronze Layer DDL & Load Procedure (8th August 2026)

- Added `ddl_bronze.sql`, defining the six `bronze` schema tables
- Added `proc_load_bronze.sql`, a stored procedure (`bronze.load_bronze`) that truncates and reloads all six bronze tables from their source CSV files via `BULK INSERT`
- Added error handling (`TRY`/`CATCH`) and per-table load timing to the load procedure
- Added row count and sample data verification queries for the bronze layer

## v0.1.0 Initial Setup (7th August 2026)

- Initial project structure (`docs/`, `scripts/`)
- Database initialization script (`init_database.sql`) creating `bronze`, `silver`, and `gold` schemas
- Data architecture diagram
