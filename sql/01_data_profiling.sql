-- ============================================================
-- FILE 1: DATA PROFILING & ISSUES LOG DISCOVERY
-- Raw Table: "Copy of online_retail_II" (kept untouched)
-- ============================================================

-- 1A. Verify date format consistency (all rows use DD-MM-YYYY HH:MM)
SELECT
    CASE
        WHEN field5 LIKE '%-%' THEN 'Has hyphen (-)'
        WHEN field5 LIKE '%/%' THEN 'Has slash (/)'
        ELSE 'Other'
    END AS date_separator,
    COUNT(*) AS row_count,
    MIN(field5) AS sample_1,
    MAX(field5) AS sample_2
FROM "Copy of online_retail_II"
WHERE field1 <> 'Invoice'
GROUP BY date_separator;

-- 1B. Issues Log summary counts (save result as outputs/01_issues_log.csv)
SELECT 'Header row embedded as data' AS metric, COUNT(*) AS row_count FROM "Copy of online_retail_II" WHERE field1 = 'Invoice'
UNION ALL
SELECT 'Raw data rows (excluding header)', COUNT(*) FROM "Copy of online_retail_II" WHERE field1 <> 'Invoice'
UNION ALL
SELECT 'Missing Customer ID', COUNT(*) FROM "Copy of online_retail_II" WHERE field1 <> 'Invoice' AND (field7 IS NULL OR TRIM(field7) = '')
UNION ALL
SELECT 'Cancelled invoices (C%)', COUNT(*) FROM "Copy of online_retail_II" WHERE field1 <> 'Invoice' AND field1 LIKE 'C%'
UNION ALL
SELECT 'Non-positive Quantity (<= 0)', COUNT(*) FROM "Copy of online_retail_II" WHERE field1 <> 'Invoice' AND CAST(field4 AS REAL) <= 0
UNION ALL
SELECT 'Zero/negative Price (<= 0)', COUNT(*) FROM "Copy of online_retail_II" WHERE field1 <> 'Invoice' AND CAST(field6 AS REAL) <= 0
UNION ALL
SELECT 'Non-product StockCodes', COUNT(*) FROM "Copy of online_retail_II" WHERE field1 <> 'Invoice' AND UPPER(TRIM(field2)) IN ('POST','D','M','DOT','C2','BANK CHARGES','AMAZONFEE','S','CRUK','PADS','B')
UNION ALL
SELECT 'Text format dates (not YYYY-MM-DD)', COUNT(*) FROM "Copy of online_retail_II" WHERE field1 <> 'Invoice' AND field5 NOT GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]*'
UNION ALL
SELECT 'Extra duplicate rows', COALESCE((
    SELECT SUM(dup_count - 1)
    FROM (
        SELECT COUNT(*) AS dup_count
        FROM "Copy of online_retail_II"
        WHERE field1 <> 'Invoice'
        GROUP BY field1, field2, field3, field4, field5, field6, field7, field8
        HAVING COUNT(*) > 1
    )
), 0);

-- 1C. Discover all non-product StockCodes (normal products start with 5 digits)
SELECT
    field2 AS stock_code,
    field3 AS description,
    COUNT(*) AS row_count,
    ROUND(SUM(CAST(field4 AS REAL) * CAST(field6 AS REAL)), 2) AS raw_revenue
FROM "Copy of online_retail_II"
WHERE field1 <> 'Invoice'
  AND field2 NOT GLOB '[0-9][0-9][0-9][0-9][0-9]*'
GROUP BY field2, field3
ORDER BY row_count DESC;