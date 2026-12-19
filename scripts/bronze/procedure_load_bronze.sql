185 lines (153 loc) · 8.79 KB
/*
===============================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
===============================================================================
Script Purpose:
    This stored procedure loads data into the 'bronze' schema from external CSV files.
    It performs the following actions:
    - Truncates the bronze tables before loading data.
    - Uses the `COPY` command to load bulk data from CSV files into bronze tables.
    - Reports the number of rows loaded and the time taken for each table,
      plus the start time, end time and total duration of the whole run.
    - Tracks which table is currently loading, so that any failure can be traced
      to a specific step.
    - On failure, prints the SQLSTATE, message, detail and context, then re-raises
      the original error so the caller (psql, Airflow, a scheduler) sees the run
      as failed.

Parameters:
    None.
      This stored procedure does not accept any parameters or return any values.

Usage Example:
    CALL bronze.load_bronze();

Note:
    - The FROM paths point to 'C:/Users/ThinkPad/Desktop/SQL_DE/SQL_DW_Medallion_Project/source_*'
      This is the local location where my datasets are saved.
    - The load is all-or-nothing: A procedure with an EXCEPTION block runs inside a subtransaction,
      so if any step fails, the TRUNCATE and COPY statements from earlier steps are rolled back too.
      The bronze tables keep their previous data rather than ending up half-loaded.
    - The procedure is safe to rerun: each table is truncated before it is loaded,
      so running it again after a failure never creates duplicate rows.
    - Progress and errors are reported with RAISE NOTICE, which is only visible in the
      current session. A permanent load log is not part of this procedure.
===============================================================================
*/

CREATE OR REPLACE PROCEDURE bronze.load_bronze()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows         BIGINT;
    v_step         TEXT := 'initialising';   -- tracks which table is loading, and therefore tells us which file failed for error messages
    v_batch_start  TIMESTAMPTZ;               --TIMESTAMPTZ (short for TIMESTAMP WITH TIME ZONE)
    v_step_start   TIMESTAMPTZ;
    v_err_state    TEXT;
    v_err_msg      TEXT;
    v_err_detail   TEXT;
    v_err_context  TEXT;
BEGIN
    v_batch_start := clock_timestamp();
    RAISE NOTICE '==================================================================';
    RAISE NOTICE 'Loading THE BRONZE LAYER - started at %',
        to_char(v_batch_start, 'YYYY-MM-DD HH24:MI:SS');  -- converts a datetime variable (v_batch_start) into a 24-hour string formatted like 2026-12-19 18:02:00
    RAISE NOTICE '==================================================================';

    ----------------------------------------------------------------
    v_step := 'bronze.crm_cust_info';
    v_step_start := clock_timestamp();
    RAISE NOTICE '[%] Loading CRM customer information...', to_char(v_step_start, 'HH24:MI:SS');

    TRUNCATE TABLE bronze.crm_cust_info;

    COPY bronze.crm_cust_info
    FROM 'C:/Users/ThinkPad/Desktop/SQL_DE/SQL_DW_Medallion_Project/source_crm/cust_info.csv'
    WITH (FORMAT CSV, HEADER, DELIMITER ',');

    GET DIAGNOSTICS v_rows = ROW_COUNT;
    RAISE NOTICE '[%] crm_cust_info: % rows loaded in % s',
        to_char(clock_timestamp(), 'HH24:MI:SS'), v_rows,
        round(extract(epoch FROM clock_timestamp() - v_step_start)::numeric, 2);
    RAISE NOTICE '------------------------------------------------------------------';

    ----------------------------------------------------------------
    v_step := 'bronze.crm_prd_info';
    v_step_start := clock_timestamp();
    RAISE NOTICE '[%] Loading CRM product information...', to_char(v_step_start, 'HH24:MI:SS');

    TRUNCATE TABLE bronze.crm_prd_info;

    COPY bronze.crm_prd_info
    FROM 'C:/Users/ThinkPad/Desktop/SQL_DE/SQL_DW_Medallion_Project/source_crm/prd_info.csv'
    WITH (FORMAT CSV, HEADER, DELIMITER ',');

    GET DIAGNOSTICS v_rows = ROW_COUNT;
    RAISE NOTICE '[%] crm_prd_info: % rows loaded in % s',
        to_char(clock_timestamp(), 'HH24:MI:SS'), v_rows,
        round(extract(epoch FROM clock_timestamp() - v_step_start)::numeric, 2);
    RAISE NOTICE '------------------------------------------------------------------';

    ----------------------------------------------------------------
    v_step := 'bronze.crm_sales_details';
    v_step_start := clock_timestamp();
    RAISE NOTICE '[%] Loading CRM sales details...', to_char(v_step_start, 'HH24:MI:SS');

    TRUNCATE TABLE bronze.crm_sales_details;

    COPY bronze.crm_sales_details
    FROM 'C:/Users/ThinkPad/Desktop/SQL_DE/SQL_DW_Medallion_Project/source_crm/sales_details.csv'
    WITH (FORMAT CSV, HEADER, DELIMITER ',');

    GET DIAGNOSTICS v_rows = ROW_COUNT;
    RAISE NOTICE '[%] crm_sales_details: % rows loaded in % s',
        to_char(clock_timestamp(), 'HH24:MI:SS'), v_rows,
        round(extract(epoch FROM clock_timestamp() - v_step_start)::numeric, 2);
    RAISE NOTICE '------------------------------------------------------------------';

    ----------------------------------------------------------------
    v_step := 'bronze.erp_cust_az12';
    v_step_start := clock_timestamp();
    RAISE NOTICE '[%] Loading ERP customer information...', to_char(v_step_start, 'HH24:MI:SS');

    TRUNCATE TABLE bronze.erp_cust_az12;

    COPY bronze.erp_cust_az12
    FROM 'C:/Users/ThinkPad/Desktop/SQL_DE/SQL_DW_Medallion_Project/source_erp/CUST_AZ12.csv'
    WITH (FORMAT CSV, HEADER, DELIMITER ',');

    GET DIAGNOSTICS v_rows = ROW_COUNT;
    RAISE NOTICE '[%] erp_cust_az12: % rows loaded in % s',
        to_char(clock_timestamp(), 'HH24:MI:SS'), v_rows,
        round(extract(epoch FROM clock_timestamp() - v_step_start)::numeric, 2);
    RAISE NOTICE '------------------------------------------------------------------';

    ----------------------------------------------------------------
    v_step := 'bronze.erp_loc_a101';
    v_step_start := clock_timestamp();
    RAISE NOTICE '[%] Loading ERP location information...', to_char(v_step_start, 'HH24:MI:SS');

    TRUNCATE TABLE bronze.erp_loc_a101;

    COPY bronze.erp_loc_a101
    FROM 'C:/Users/ThinkPad/Desktop/SQL_DE/SQL_DW_Medallion_Project/source_erp/loc_a101.csv'
    WITH (FORMAT CSV, HEADER, DELIMITER ',');

    GET DIAGNOSTICS v_rows = ROW_COUNT;
    RAISE NOTICE '[%] erp_loc_a101: % rows loaded in % s',
        to_char(clock_timestamp(), 'HH24:MI:SS'), v_rows,
        round(extract(epoch FROM clock_timestamp() - v_step_start)::numeric, 2);
    RAISE NOTICE '------------------------------------------------------------------';

    ----------------------------------------------------------------
    v_step := 'bronze.erp_px_cat_g1v2';
    v_step_start := clock_timestamp();
    RAISE NOTICE '[%] Loading ERP product category information...', to_char(v_step_start, 'HH24:MI:SS');

    TRUNCATE TABLE bronze.erp_px_cat_g1v2;

    COPY bronze.erp_px_cat_g1v2
    FROM 'C:/Users/ThinkPad/Desktop/SQL_DE/SQL_DW_Medallion_Project/source_erp/px_cat_g1v2.csv'
    WITH (FORMAT CSV, HEADER, DELIMITER ',');

    GET DIAGNOSTICS v_rows = ROW_COUNT;
    RAISE NOTICE '[%] erp_px_cat_g1v2: % rows loaded in % s',
        to_char(clock_timestamp(), 'HH24:MI:SS'), v_rows,
        round(extract(epoch FROM clock_timestamp() - v_step_start)::numeric, 2);

    ----------------------------------------------------------------
    RAISE NOTICE '==================================================================';
    RAISE NOTICE 'Bronze layer loading completed successfully at % (total: % s)',
        to_char(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS'),
        round(extract(epoch FROM clock_timestamp() - v_batch_start)::numeric, 2);
    RAISE NOTICE '==================================================================';

EXCEPTION
    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS
            v_err_state   = RETURNED_SQLSTATE,
            v_err_msg     = MESSAGE_TEXT,
            v_err_detail  = PG_EXCEPTION_DETAIL,
            v_err_context = PG_EXCEPTION_CONTEXT;

        RAISE NOTICE '==================================================================';
        RAISE NOTICE 'BRONZE LOAD FAILED at % during step: %',
            to_char(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS'), v_step;
        RAISE NOTICE 'SQLSTATE: %', v_err_state;
        RAISE NOTICE 'Message : %', v_err_msg;
        RAISE NOTICE 'Detail  : %', COALESCE(v_err_detail, '(none)');
        RAISE NOTICE 'Context : %', v_err_context;
        RAISE NOTICE '==================================================================';
    
        RAISE; -- It rethrows the original error after displaying the diagnostic information.
              -- Without it, the procedure could report an error but appear to have completed successfully from the caller's perspective.
END;
$$;

