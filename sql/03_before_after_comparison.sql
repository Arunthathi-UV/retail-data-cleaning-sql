-- ============================================================
-- FILE 3: BEFORE-AND-AFTER VALIDATION COMPARISON
-- Compares Raw ("Copy of online_retail_II") vs Cleaned (retail_cleaned)
-- ============================================================

SELECT
    'Raw Data (excl. header row)' AS dataset_stage,
    COUNT(*) AS total_rows,
    ROUND(SUM(CAST(field4 AS REAL) * CAST(field6 AS REAL)), 2) AS total_revenue,
    COUNT(DISTINCT CASE WHEN field7 IS NOT NULL AND TRIM(field7) <> '' THEN TRIM(field7) END) AS distinct_customers,
    COUNT(DISTINCT TRIM(field1)) AS distinct_invoices
FROM "Copy of online_retail_II"
WHERE field1 <> 'Invoice'

UNION ALL

SELECT
    'Cleaned Data (retail_cleaned)' AS dataset_stage,
    COUNT(*) AS total_rows,
    ROUND(SUM(revenue), 2) AS total_revenue,
    COUNT(DISTINCT customer_id) AS distinct_customers,
    COUNT(DISTINCT invoice_no) AS distinct_invoices
FROM retail_cleaned;