/*
------------------------------------------------------------------------------------
Create Database Database and Schemas
------------------------------------------------------------------------------------
 Script Purpose:
  This script creates a new database named 'DataWarehouse' after checking whether it already exists.
  If the database exists, it is dropped and recreated. Additionally, the script sets up three schemas within the database: 'bronze', 'silver', 'gold'.

WARNING:
  Running this script will drop the entire 'DataWarehouse' database if it exists, and therefore
  all the data in the database will be permanently deleted.
  Make sure you have proper backups before running this script.
*/

-- Drop and recreate the 'DataWarehouse' database--

DROP DATABASE IF EXISTS Datawarehouse;

CREATE Database DataWarehouse;


-- create schemas--

CREATE SCHEMA bronze;
CREATE SCHEMA silver;
CREATE SCHEMA gold;
