/*
Creates a new database with three different schemas: 'bronze', 'silver' and 'gold'.
If the database already exists, is it dropped before its recreation.

WARNING: All the database information will be permanently deleted if it already exists.
Ensure you have proper backups before running this script.
*/

USE master;
GO

--Drops the 'DataWarehouse' database, if it already exists.
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'DataWarehouse')
BEGIN
	ALTER DATABASE DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
	DROP DATABASE DataWarehouse;
END;
GO

--Creates the 'DataWarehouse' table.
CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO

--Creates the Schemas.
CREATE SCHEMA bronze;
GO
CREATE SCHEMA silver;
GO
CREATE SCHEMA gold;