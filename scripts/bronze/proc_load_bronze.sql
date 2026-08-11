/*
This stored procedure loads data into the 'bronze' schema from external CSV files. 
It performs the following actions:
	-Truncates the bronze tables before loading data.
    -Uses the `BULK INSERT` command to load data from the csv Files to the bronze tables.

Usage example:
	USE DataWarehouse;
    EXEC bronze.load_bronze;
*/

USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
	--Variables used to calculate the execution time of each process.
	DECLARE @start_time DATETIME, @end_time DATETIME;

	--Variables used to calculate the execution time of the whole process.
	DECLARE @batch_start_time DATETIME, @batch_end_time DATETIME;

	BEGIN TRY
		
		SET @batch_start_time = GETDATE();

		PRINT '==============================';
		PRINT 'Loading Bronze Layer';
		PRINT '==============================';

		PRINT '------------------------------';
		PRINT 'Loading CRM Tables';
		PRINT '------------------------------';

		--bronze.crm_cust_info table

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.crm_cust_info';

		--First, before a BULK INSERT, the table needs to be empty. Otherwise the data will be duplicated on re-run.
		TRUNCATE TABLE bronze.crm_cust_info;

		PRINT '>> Inserting data into: bronze.crm_cust_info';

		--SQL statement used to efficiently load a large data file directly into a database table.
		--NOTE: Update the file path to match your local folder structure.
		BULK INSERT bronze.crm_cust_info
		FROM 'C:\Users\Miguel\Desktop\programming_projects\data_warehouse\datasets\source_crm\cust_info.csv'
		WITH (
			FIRSTROW = 2,			--Skip the 1st row
			FIELDTERMINATOR = ',',	--Every field is separated by a ','
			TABLOCK					--Locks the entire table instead of just the rows being touched, making big operations faster
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(millisecond, @start_time, @end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '------------------------------';

		--bronze.crm_prd_info table

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.crm_prd_info';
		TRUNCATE TABLE bronze.crm_prd_info;
	
		PRINT '>> Inserting data into: bronze.crm_prd_info';
		BULK INSERT bronze.crm_prd_info
		FROM 'C:\Users\Miguel\Desktop\programming_projects\data_warehouse\datasets\source_crm\prd_info.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(millisecond, @start_time, @end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '------------------------------';

		--bronze.crm_sales_details table

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.crm_sales_details';
		TRUNCATE TABLE bronze.crm_sales_details;

		PRINT '>> Inserting data into: bronze.crm_sales_details';
		BULK INSERT bronze.crm_sales_details
		FROM 'C:\Users\Miguel\Desktop\programming_projects\data_warehouse\datasets\source_crm\sales_details.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(millisecond, @start_time, @end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '------------------------------';

		PRINT '------------------------------';
		PRINT 'Loading ERP Tables';
		PRINT '------------------------------';

		--bronze.erp_cust_az12 table

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.erp_cust_az12';
		TRUNCATE TABLE bronze.erp_cust_az12;

		PRINT '>> Inserting data into: bronze.erp_cust_az12';
		BULK INSERT bronze.erp_cust_az12
		FROM 'C:\Users\Miguel\Desktop\programming_projects\data_warehouse\datasets\source_erp\cust_az12.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(millisecond, @start_time, @end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '------------------------------';

		--bronze.erp_loc_a101 table

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.erp_loc_a101';
		TRUNCATE TABLE bronze.erp_loc_a101;

		PRINT '>> Inserting data into: bronze.erp_loc_a101';
		BULK INSERT bronze.erp_loc_a101
		FROM 'C:\Users\Miguel\Desktop\programming_projects\data_warehouse\datasets\source_erp\loc_a101.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(millisecond, @start_time, @end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '------------------------------';

		--bronze.erp_px_cat_g1v2

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.erp_px_cat_g1v2';
		TRUNCATE TABLE bronze.erp_px_cat_g1v2;

		PRINT '>> Inserting data into: bronze.erp_px_cat_g1v2';
		BULK INSERT bronze.erp_px_cat_g1v2
		FROM 'C:\Users\Miguel\Desktop\programming_projects\data_warehouse\datasets\source_erp\px_cat_g1v2.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(millisecond, @start_time, @end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '------------------------------';

		SET @batch_end_time = GETDATE();
		PRINT '================================';
		PRINT 'BRONZE LAYER LOADING IS COMPLETE';
		PRINT 'Total load duration: ' + CAST(DATEDIFF(millisecond, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' milliseconds';
		PRINT '================================';

	END TRY
	BEGIN CATCH
		PRINT '================================================';
		PRINT 'ERROR OCCURRED DURING LOADING OF THE BRONZE LAYER';
		PRINT 'Error message: ' + ERROR_MESSAGE();
		PRINT 'Error number: ' + CAST(ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error state: ' + CAST(ERROR_STATE() AS NVARCHAR);
		PRINT '=================================================';
	END CATCH

	BEGIN TRY
		--Sanity check to visualize if every row from the csv files were successfully inserted on the tables.
		SELECT 'crm_cust_info' AS table_name, COUNT(*) AS row_count FROM bronze.crm_cust_info
		UNION ALL
		SELECT 'crm_prd_info', COUNT(*) FROM bronze.crm_prd_info
		UNION ALL
		SELECT 'crm_sales_details', COUNT(*) FROM bronze.crm_sales_details
		UNION ALL
		SELECT 'erp_cust_az12', COUNT(*) FROM bronze.erp_cust_az12
		UNION ALL
		SELECT 'erp_loc_a101', COUNT(*) FROM bronze.erp_loc_a101
		UNION ALL
		SELECT 'erp_px_cat_g1v2', COUNT(*) FROM bronze.erp_px_cat_g1v2;

		--Sample preview of rows from each table to visually verify if the columns and data seem correct.
		SELECT TOP 10 * FROM bronze.crm_cust_info;
		SELECT TOP 10 * FROM bronze.crm_prd_info;
		SELECT TOP 10 * FROM bronze.crm_sales_details;
		SELECT TOP 10 * FROM bronze.erp_cust_az12;
		SELECT TOP 10 * FROM bronze.erp_loc_a101;
		SELECT TOP 10 * FROM bronze.erp_px_cat_g1v2;
	END TRY
		BEGIN CATCH
		PRINT '================================================';
		PRINT 'ERROR OCCURRED DURING BRONZE LAYER DATA VERIFICATIONS';
		PRINT 'Error message: ' + ERROR_MESSAGE();
		PRINT 'Error number: ' + CAST(ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error state: ' + CAST(ERROR_STATE() AS NVARCHAR);
		PRINT '=================================================';
	END CATCH
END