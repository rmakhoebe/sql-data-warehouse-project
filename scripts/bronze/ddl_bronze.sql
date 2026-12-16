/*
===============================================================================
DDL Script: Create Bronze Tables
===============================================================================
Script Purpose:
    This script creates tables in the 'bronze' schema, dropping existing tables
    if they already exist.
    We use the transaction block "BEGIN; and COMMIT;" so that if the creation fails, the old table is not permanently lost.
     Run this script to re-define the DDL structure of 'bronze' Tables
===============================================================================
*/
BEGIN;

DROP TABLE IF EXISTS bronze.crm_cust_info;

CREATE TABLE bronze.crm_cust_info(
cst_id INT,
cst_key varchar(50),
cst_firstname varchar (50),
cst_lastname varchar (50),
cst_marital_status varchar (50),
cst_gndr varchar (50),
cst_create_date  DATE
);
COMMIT;



BEGIN;

DROP TABLE IF EXISTS bronze.crm_prd_info;

CREATE TABLE bronze.crm_prd_info(
prd_id INT,
prd_key varchar(50),
prd_nm varchar (50),
prd_cost INT,
prd_line varchar (50),
prd_start_dt DATE,
prd_end_dt DATE
);
COMMIT;

BEGIN;
DROP TABLE IF EXISTS bronze.crm_sales_details;
CREATE TABLE bronze.crm_sales_details(
sls_ord_num VARCHAR (50),
sls_prd_key VARCHAR (50),
sls_cust_id INT,
sls_order_dt INT,
sls_ship_dt INT,
sls_due_dt INT,
sls_sales INT,
sls_quantity INT,
sls_price INT
);
COMMIT;

BEGIN;
DROP TABLE IF EXISTS bronze.erp_cust_az12;
CREATE TABLE bronze.erp_cust_az12(
cid varchar (50),
bdate DATE,
gen varchar (20)
);
COMMIT;


BEGIN;
DROP TABLE IF EXISTS bronze.erp_loc_a101;
CREATE TABLE bronze.erp_loc_a101 (
cid varchar (50),
cntry varchar (50)
);
COMMIT;


BEGIN;
DROP TABLE IF EXISTS bronze.erp_px_cat_g1v2;
CREATE TABLE bronze.erp_px_cat_g1v2 (
id varchar (50),
cat varchar (50),
subcat varchar (50),
maintenance varchar (50)
);
COMMIT;
