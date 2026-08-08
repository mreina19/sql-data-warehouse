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

---

## Project Requirements

### Building the Data Warehouse (Data Engineering)

#### Objective
Develop a modern data warehouse using SQL Server to consolidate sales data, enabling analytical reporting and informed decision-making.

---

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
5. Execute the procedure to load all six source tables:
   ```sql
   EXEC bronze.load_bronze;
   ```

---

## Project Structure
```
sql-data-warehouse/
│
├── datasets/                           # Raw source CSV files (ERP and CRM)
│   ├── source_crm/                     # cust_info.csv, prd_info.csv, sales_details.csv
│   ├── source_erp/                     # CUST_AZ12.csv, LOC_A101.csv, PX_CAT_G1V2.csv
│
├── docs/                               # Project documentation and architecture details
│   ├── data_architecture.png           # Represents the workflow of the data warehouse
│
├── scripts/                            # SQL scripts for ETL and transformations
│   ├── init_database.sql               # Database and schemas creation
│   ├── bronze/                         # Scripts for the bronze layer
│   │   ├── ddl_bronze.sql              # Creates tables in the bronze schema
│   │   ├── proc_load_bronze.sql        # Stored procedure to load CSV data into bronze tables
│
├── README.md                           # Project overview and instructions
├── CHANGELOG.md                        # Log of notable changes across versions
├── .gitignore                          # Files and directories to be ignored by Git

```

---
