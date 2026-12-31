/*
Run after loading silver and creating the gold views.
Every check returns its name and the number of failing rows. Expected: 0.
*/
SELECT 'duplicate customers' AS check_name, COUNT(*) AS failed_rows
FROM (SELECT cst_id FROM silver.crm_cust_info GROUP BY cst_id HAVING COUNT(*) > 1) AS d
UNION ALL
SELECT 'untrimmed customer names', COUNT(*)
FROM silver.crm_cust_info
WHERE cst_firstname LIKE ' %' OR cst_firstname LIKE '% ' OR cst_lastname LIKE ' %' OR cst_lastname LIKE '% '
UNION ALL
SELECT 'product ends before it starts', COUNT(*)
FROM silver.crm_prd_info WHERE prd_end_dt < prd_start_dt
UNION ALL
SELECT 'sales not equal to quantity * price', COUNT(*)
FROM silver.crm_sales_details
WHERE sls_sales IS NULL OR sls_price IS NULL OR sls_sales <= 0 OR sls_price <= 0
   OR sls_sales != sls_quantity * sls_price
UNION ALL
SELECT 'order date after ship or due date', COUNT(*)
FROM silver.crm_sales_details WHERE sls_order_dt > sls_ship_dt OR sls_order_dt > sls_due_dt
UNION ALL
SELECT 'birthdate in the future', COUNT(*)
FROM silver.erp_cust_az12 WHERE bdate > GETDATE()
UNION ALL
SELECT 'sales without a customer', COUNT(*)
FROM gold.fact_sales WHERE customer_key IS NULL
UNION ALL
SELECT 'sales without a product', COUNT(*)
FROM gold.fact_sales WHERE product_key IS NULL;
