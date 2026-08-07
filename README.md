This project is going to demonstrate a data warehousing and analytics solution, from building a data warehouse to generating actionable insights. 
It will highlight the industry's best practices in data engineering and analytics.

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

## Project Structure
```
sql-data-warehouse/
│
├── docs/                               # Project documentation and architecture details
│   ├── data_architecture.png           # Represents the workflow of the data warehouse
│
├── scripts/                            # SQL scripts for ETL and transformations
│   ├── init_database.sql               # Database and schemas creation
│
├── .gitignore                          # Files and directories to be ignored by Git
├── CHANGELOG.md                        # History of changes made to the project
├── README.md                           # Project overview and instructions

```

---