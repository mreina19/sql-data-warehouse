This project is going to demonstrate a data warehousing and analytics solution, from building a data warehouse to generating actionable insights. 
It will highlight the industry's best practices in data engineering and analytics.

See [CHANGELOG.md](CHANGELOG.md) for project history.

---
## Data Architecture

The data architecture for this project will follow Medallion Architecture **Bronze**, **Silver**, and **Gold** layers:
![Data Architecture](docs/data_architecture.png)

1. **Bronze Layer**: Stores raw data as-is from the source systems. Data will be ingested from CSV Files into SQL Server Database.
2. **Silver Layer**: This layer includes data cleansing, standardization, and normalization processes to prepare data for analysis.
3. **Gold Layer**: Houses business-ready data modeled into a star schema required for reporting and analytics.

### Data Flow
![Data Flow](docs/data_flow.png)

### Data Integration
The diagram below shows how the CRM and ERP source tables relate to one another:
![Data Integration](docs/data_integration.png)

### Data Model
The Gold layer is structured as a star schema, with `gold.fact_sales` at the center connected to `gold.dim_customers` and `gold.dim_products`:
![Data Model](docs/data_model.png)

See [docs/data_catalog.md](docs/data_catalog.md) for a full column-level description of every Gold layer view.

---

## Project Requirements

### Building the Data Warehouse (Data Engineering)

#### Objective
Develop a modern data warehouse using SQL Server to consolidate sales data, enabling analytical reporting and informed decision-making.

### BI: Analytics & Reporting (Data Analysis)

#### Objective
Develop SQL-based analytics to deliver detailed insights into:
- **Customer Behavior**
- **Product Performance**
- **Sales Trends**

## How to Run

1. Run `scripts/init_database.sql` to create the `DataWarehouse` database and its `bronze`, `silver`, and `gold` schemas.
2. Run `scripts/bronze/ddl_bronze.sql` to create the bronze layer tables.
3. Update the file paths inside `scripts/bronze/proc_load_bronze.sql` to point to your local `datasets/` folder.
4. Run `scripts/bronze/proc_load_bronze.sql` once to create the `bronze.load_bronze` stored procedure.
5. Execute the procedure to load all six bronze tables:
   ```sql
   USE DataWarehouse;
   EXEC bronze.load_bronze;
   ```
6. Run `scripts/silver/ddl_silver.sql` to create the silver layer tables.
7. Run `scripts/silver/proc_load_silver.sql` once to create the `silver.load_silver` stored procedure.
8. Execute the procedure to cleanse, transform, and load the bronze data into the silver tables:
   ```sql
   USE DataWarehouse;
   EXEC silver.load_silver;
   ```
9. Run `tests/quality_check_silver.sql` to validate data quality and consistency across the silver layer.
10. Run `scripts/gold/ddl_gold.sql` to create the `gold.dim_customers`, `gold.dim_products`, and `gold.fact_sales` views.
11. Run `tests/quality_check_gold.sql` to validate the Gold layer's surrogate keys and dimension-to-fact connectivity.
12. Query the Gold layer views directly for reporting and analysis, e.g.:
    ```sql
    SELECT * FROM gold.fact_sales;
    ```

---

## Project Structure
```
sql-data-warehouse/
│
├── datasets/                           # Raw source CSV files (ERP and CRM)
│   ├── source_crm/                     # cust_info.csv, prd_info.csv, sales_details.csv
│   ├── source_erp/                     # cust_az12.csv, loc_a101.csv, px_cat_g1v2.csv
│
├── docs/                               # Project documentation and architecture details
│   ├── data_architecture.png           # Represents the layered architecture of the data warehouse
│   ├── data_catalog.md                 # Column-level documentation for the gold layer views
│   ├── data_flow.png                   # Represents the flow of data through the warehouse
│   ├── data_integration.png            # Represents how the CRM and ERP source tables relate to each other
│   ├── data_model.png                  # Represents the gold layer star schema
│
├── scripts/                            # SQL scripts for ETL and transformations
│   ├── init_database.sql               # Database and schemas creation
│   ├── bronze/                         # Scripts for the bronze layer
│   │   ├── ddl_bronze.sql              # Creates tables in the bronze schema
│   │   ├── proc_load_bronze.sql        # Stored procedure to load CSV data into bronze tables
│   ├── silver/                         # Scripts for the silver layer
│   │   ├── ddl_silver.sql              # Creates tables in the silver schema
│   │   ├── proc_load_silver.sql        # Stored procedure to cleanse and load bronze data into silver tables
│   ├── gold/                           # Scripts for the gold layer
│   │   ├── ddl_gold.sql                # Creates the dimension and fact views in the gold schema
│
├── tests/                              # Test scripts and quality files
│   ├── quality_check_silver.sql        # Validates data quality and consistency in the silver layer
│   ├── quality_check_gold.sql          # Validates surrogate keys and fact-to-dimension connectivity in the gold layer
│
├── README.md                           # Project overview and instructions
├── CHANGELOG.md                        # Log of notable changes across versions
├── .gitignore                          # Files and directories to be ignored by Git

```

---
