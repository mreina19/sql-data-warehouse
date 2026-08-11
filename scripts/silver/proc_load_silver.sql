/*
This stored procedure performs the ETL (Extract, Transform, Load) process to populate the 'silver' schema tables from the 'bronze' tables.
It performs the following actions:
	-Truncates the silver tables before loading data.
    -Uses INSERT INTO ... SELECT to transform and load data from the bronze tables into the silver tables.

Usage example:
	USE DataWarehouse;
    EXEC silver.load_silver;
*/

USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
	--Variables used to calculate the execution time of each process.
	DECLARE @start_time DATETIME, @end_time DATETIME;

	--Variables used to calculate the execution time of the whole process.
	DECLARE @batch_start_time DATETIME, @batch_end_time DATETIME;

	BEGIN TRY

		SET @batch_start_time = GETDATE();

		PRINT '==============================';
		PRINT 'Loading Silver Layer';
		PRINT '==============================';

		PRINT '------------------------------';
		PRINT 'Loading CRM Tables';
		PRINT '------------------------------';

		--silver.crm_cust_info table

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: silver.crm_cust_info';

		--First, before a INSERT, the table needs to be empty. Otherwise the data will be duplicated on re-run.
		TRUNCATE TABLE silver.crm_cust_info;

		PRINT '>> Inserting data into: silver.crm_cust_info';
		INSERT INTO silver.crm_cust_info(
			cst_id,
			cst_key,
			cst_firstname,
			cst_lastname,
			cst_marital_status,
			cst_gndr,
			cst_create_date
		)

		SELECT 
		cst_id,
		cst_key,
		TRIM(cst_firstname) AS cst_firstname,	--Removing unwanted spaces
		TRIM(cst_lastname) AS cst_lastname,
		CASE WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'		--Normalize marital status and gender values to a readable format (Data Normalization & Standardization)
			 WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
			 ELSE 'n/a'
		END AS cst_marital_status,
		CASE WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
			 WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
			 ELSE 'n/a'		--Handling missing data by adding 'n/a' as a default value
		END AS cst_gndr,
		cst_create_date
		FROM (
			SELECT *, 
			ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) as flag_last	--Removing duplicates by selecting the most recent record per customer
			FROM bronze.crm_cust_info
			WHERE cst_id IS NOT NULL
		)t 
		WHERE flag_last = 1;

		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(millisecond, @start_time, @end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '------------------------------';

		--silver.crm_prd_info table

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: silver.crm_prd_info';
		TRUNCATE TABLE silver.crm_prd_info;
		PRINT '>> Inserting data into: silver.crm_prd_info';

		INSERT INTO silver.crm_prd_info (
			prd_id,
			cat_id,
			prd_key,
			prd_nm,
			prd_cost,
			prd_line,
			prd_start_dt,
			prd_end_dt
		)

		SELECT
		prd_id,
		REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_')	 AS cat_id,	--Extracts cat_id to match the format of id in 'silver.erp_px_cat_g1v2' for joining (Derived Columns)
		SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,			--Extracts prd_key to match the format of sls_prd_key in 'silver.crm_sales_details' for joining
		prd_nm,
		ISNULL(prd_cost, 0) AS prd_cost,	--Replaces the prd_cost NULL values with a 0
		CASE UPPER(TRIM(prd_line))			--Data Normalization & Standardization
			 WHEN 'M' THEN 'Mountain'
			 WHEN 'R' THEN 'Road'
			 WHEN 'S' THEN 'Other'
			 WHEN 'T' THEN 'Touring'
			 ELSE 'n/a'		--Handling missing data by adding 'n/a' as a default value
		END AS prd_line,
		prd_start_dt,
		DATEADD(
			DAY, -1, LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)
		) AS prd_end_dt		--Derives the product end date as the day before the next version of the same product starts (Data Enrichment)
		FROM bronze.crm_prd_info;

		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(millisecond, @start_time, @end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '------------------------------';

		--silver.crm_sales_details table

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: silver.crm_sales_details';
		TRUNCATE TABLE silver.crm_sales_details;
		PRINT '>> Inserting data into: silver.crm_sales_details';

		INSERT INTO silver.crm_sales_details (
			sls_ord_num,
			sls_prd_key,
			sls_cust_id,
			sls_order_dt,
			sls_ship_dt,
			sls_due_dt,
			sls_sales,
			sls_quantity,
			sls_price
		)

		SELECT
		sls_ord_num,
		sls_prd_key,
		sls_cust_id,
		CASE WHEN sls_order_dt = 0 OR LEN(sls_order_dt) != 8 THEN NULL		--Handling invalid data (date cannot have more or less than 8 digits)
			 ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)				--Data casting (date should not be in a INT format)
		END AS sls_order_dt,
		CASE WHEN sls_ship_dt = 0 OR LEN(sls_ship_dt) != 8 THEN NULL
			 ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
		END AS sls_ship_dt,
		CASE WHEN sls_due_dt = 0 OR LEN(sls_due_dt) != 8 THEN NULL
			 ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
		END AS sls_due_dt,
		CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
			 THEN sls_quantity * ABS(sls_price)
			 ELSE sls_sales
		END AS sls_sales,	--Recalculate sales if the original value is missing, or is incorrect
		sls_quantity,
		CASE WHEN sls_price IS NULL OR sls_price <= 0
			 THEN sls_sales / NULLIF(sls_quantity, 0)
			 ELSE sls_price
		END AS sls_price	--Derive price if the original value is invalid
		FROM bronze.crm_sales_details;

		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(millisecond, @start_time, @end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '------------------------------';

		PRINT '------------------------------';
		PRINT 'Loading ERP Tables';
		PRINT '------------------------------';

		--silver.erp_cust_az12 table

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: silver.erp_cust_az12';
		TRUNCATE TABLE silver.erp_cust_az12;
		PRINT '>> Inserting data into: silver.erp_cust_az12';

		INSERT INTO silver.erp_cust_az12 (
			cid,
			bdate,
			gen
		)

		SELECT
		CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))		--Remove the 'NAS' prefix, if present
			 ELSE cid
		END AS cid,
		CASE WHEN bdate > GETDATE() THEN NULL	--Set future birthdates to NULL
			 ELSE bdate
		END AS bdate,
		CASE WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'		--Normalize gender values and hanle unknown cases
			 WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
			 ELSE 'n/a'
		END AS gen
		FROM bronze.erp_cust_az12;

		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(millisecond, @start_time, @end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '------------------------------';

		--silver.erp_loc_a101 table

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: silver.erp_loc_a101';
		TRUNCATE TABLE silver.erp_loc_a101;
		PRINT '>> Inserting data into: silver.erp_loc_a101';

		INSERT INTO silver.erp_loc_a101 (
			cid, cntry
		)

		SELECT 
		REPLACE(cid, '-', '') cid,						--Remove the '-' present in this data for joining with 'silver.crm_cust_info'
		CASE WHEN TRIM(cntry) = 'DE' THEN 'Germany'		--Data Normalization & Standardization
			 WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
			 WHEN TRIM(cntry) = '' or cntry IS NULL THEN 'n/a'
			 ELSE TRIM(cntry)
		END AS cntry
		FROM bronze.erp_loc_a101;

		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(millisecond, @start_time, @end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '------------------------------';

		--silver.erp_px_cat_g1v2 table

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: silver.erp_px_cat_g1v2';
		TRUNCATE TABLE silver.erp_px_cat_g1v2;
		PRINT '>> Inserting data into: silver.erp_px_cat_g1v2';

		INSERT INTO silver.erp_px_cat_g1v2 (
			id,
			cat,
			subcat,
			maintenance
		)

		SELECT		--No necessary changes for this table. Good quality.
		id,
		cat,
		subcat,
		maintenance
		FROM bronze.erp_px_cat_g1v2;

		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(millisecond, @start_time, @end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '------------------------------';

		
		SET @batch_end_time = GETDATE();
		PRINT '================================';
		PRINT 'SILVER LAYER LOADING IS COMPLETE';
		PRINT 'Total load duration: ' + CAST(DATEDIFF(millisecond, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '================================';

	END TRY
	BEGIN CATCH
		PRINT '================================================';
		PRINT 'ERROR OCCURRED DURING LOADING OF THE SILVER LAYER';
		PRINT 'Error message: ' + ERROR_MESSAGE();
		PRINT 'Error number: ' + CAST(ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error state: ' + CAST(ERROR_STATE() AS NVARCHAR);
		PRINT '=================================================';
	END CATCH

	BEGIN TRY
		--Sanity check to visualize if every row from the bronze tables was successfully inserted into the silver tables.
		SELECT 'crm_cust_info' AS table_name, COUNT(*) AS row_count FROM silver.crm_cust_info
		UNION ALL
		SELECT 'crm_prd_info', COUNT(*) FROM silver.crm_prd_info
		UNION ALL
		SELECT 'crm_sales_details', COUNT(*) FROM silver.crm_sales_details
		UNION ALL
		SELECT 'erp_cust_az12', COUNT(*) FROM silver.erp_cust_az12
		UNION ALL
		SELECT 'erp_loc_a101', COUNT(*) FROM silver.erp_loc_a101
		UNION ALL
		SELECT 'erp_px_cat_g1v2', COUNT(*) FROM silver.erp_px_cat_g1v2;

		--Sample preview of rows from each table to visually verify if the transformations were applied correctly.
		SELECT TOP 10 * FROM silver.crm_cust_info;
		SELECT TOP 10 * FROM silver.crm_prd_info;
		SELECT TOP 10 * FROM silver.crm_sales_details;
		SELECT TOP 10 * FROM silver.erp_cust_az12;
		SELECT TOP 10 * FROM silver.erp_loc_a101;
		SELECT TOP 10 * FROM silver.erp_px_cat_g1v2;
	END TRY
		BEGIN CATCH
		PRINT '================================================';
		PRINT 'ERROR OCCURRED DURING SILVER LAYER DATA VERIFICATIONS';
		PRINT 'Error message: ' + ERROR_MESSAGE();
		PRINT 'Error number: ' + CAST(ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error state: ' + CAST(ERROR_STATE() AS NVARCHAR);
		PRINT '=================================================';
	END CATCH
END