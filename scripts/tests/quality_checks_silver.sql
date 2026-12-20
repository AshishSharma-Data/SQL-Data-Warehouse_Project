/*
================================================================================================================
Quality Checks
================================================================================================================
Script Purpose:
  This script performs various quality checks for data consistency, accuracy, and standardization across the 'silver' schemas. It includes checks for:
  - Null or duplicate primary keys.
  - Unwanted spaces in string fields.
  - Data standardization and consistency.
  - Invalid date ranges and orders.
  - Data consistency between related fields.

Usage Notes
  - Run these check after data loading Silver Layer.
  - Investigate and resolve any siscrepancies found during the checks.
================================================================================================================
*/
  
-- ============================================
-- Data Quality Checks
-- ============================================
  
-- ============================================
-- Table: silver.crm_cust_info
-- ============================================
  
-- 1. Check for Duplicate or NULL Customer IDs
SELECT cst_id, COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

-- 2. Check for Missing Customer Information
SELECT *
FROM silver.crm_cust_info
WHERE cst_key IS NULL
   OR cst_firstname IS NULL
   OR cst_lastname IS NULL
   OR cst_create_date IS NULL;

-- 3. Check for Unwanted Spaces in Customer Names
SELECT *
FROM silver.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname)
   OR cst_lastname != TRIM(cst_lastname);

-- 4. Check for Invalid Gender and Marital Status
SELECT *
FROM silver.crm_cust_info
WHERE cst_gndr NOT IN ('Male', 'Female', 'n/a')
   OR cst_material_status NOT IN ('Married', 'Single', 'n/a')
   OR cst_gndr IS NULL
   OR cst_material_status IS NULL;

-- ============================================
-- Table: silver.crm_prd_info
-- ============================================

-- Check for nulls or Duplicates in Primary Key 
-- Expectation: No Result 
SELECT prd_id,
COUNT(*)
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT (*) > 1 OR prd_id IS NULL

--Check for unwanted Spaces
-- Expectation: No Results
SELECT prd_nm
FROM silver.crm_prd_info
WHERE prd_nm != TRIM(prd_nm)

-- Check for Nulls or Negetive Numbers
-- Exp: No Results
SELECT prd_cost
FROM silver.crm_prd_info
WHERE prd_cost < 0 OR prd_cost IS NULL

--Date Standardization & Consistency
SELECT DISTINCT prd_line
FROM silver.crm_prd_info

-- Check for Invalid Date Orders
SELECT * 
FROM silver.crm_prd_info
WHERE prd_end_dt < prd_start_dt

-- ============================================
-- Table: silver.crm_sales_details
-- ============================================
-- Check for Invalid Dates 
SELECT 
NULLIF(sls_order_dt, 0) sls_order_dt
FROM silver.crm_sales_details
WHERE sls_order_dt <= 0 
OR LEN(sls_order_dt) != 8
OR sls_order_dt > 20500101
OR sls_order_dt < 19000101;

-- Check for Invalid Date Orders

SELECT * 
FROM silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt OR sls_order_dt > sls_due_dt


-- Check Data Consistency: Between Sales, Quantity and Price
-- >> Sales = Quantity * Price
-- >> Values must not be NULL, zero or negative.

SELECT DISTINCT
sls_sales,
sls_quantity,
sls_price
FROM silver.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price
OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL
OR sls_sales <= 0 OR sls_quantity <= 0 OR sls_price <= 0
ORDER BY sls_sales, sls_quantity, sls_price

-- ============================================
-- Table: silver.erp_cust_az12
-- ============================================

-- Identify Out-of-Range Dates

SELECT DISTINCT 
bdate 
FROM silver.erp_cust_az12
WHERE bdate <'1924-01-01' OR bdate > GETDATE()

-- Date Standardization & Consistency 
SELECT DISTINCT gen
FROM silver.erp_cust_az12

-- ============================================
-- Table: silver.erp_loc_a101
-- ============================================
--Data Standardization & Consistency 
SELECT 
DISTINCT (cntry)
FROM silver.erp_loc_a101
ORDER BY cntry

-- ============================================
-- Table: silver.erp_px_cat_g1v2
-- ============================================

-- Check for unwanted Spaces
SELECT * 
FROM silver.erp_px_cat_g1v2
WHERE cat != TRIM(cat) OR subcat != TRIM(subcat) OR maintenance != TRIM(maintenance)

-- Data Standardization & Consistency 
SELECT DISTINCT(maintenance) 
FROM silver.erp_px_cat_g1v2
  
-- ============================================
-- END OF CUSTOMER DATA QUALITY CHECKS
-- ============================================




============================================
