DROP TABLE IF EXISTS retail_cleaned;

CREATE TABLE retail_cleaned AS
WITH parsed_dates AS (
    SELECT
        TRIM(field1) AS invoice_no,
        UPPER(TRIM(field2)) AS stock_code,
        TRIM(field3) AS description,
        CAST(field4 AS INTEGER) AS quantity,
        CAST(field6 AS REAL) AS unit_price,
        ROUND(CAST(field4 AS REAL) * CAST(field6 AS REAL), 2) AS revenue,
        TRIM(field7) AS customer_id,
        TRIM(field8) AS country,
        field5 AS raw_invoice_date,
        substr(field5, 1, instr(field5, '-') - 1) AS d_part,
        substr(
            substr(field5, instr(field5, '-') + 1),
            1,
            instr(substr(field5, instr(field5, '-') + 1), '-') - 1
        ) AS m_part,
        substr(
            substr(field5, instr(field5, '-') + 1),
            instr(substr(field5, instr(field5, '-') + 1), '-') + 1,
            4
        ) AS y_part,
        TRIM(
            substr(
                substr(field5, instr(field5, '-') + 1),
                instr(substr(field5, instr(field5, '-') + 1), '-') + 6
            )
        ) AS time_part
    FROM "Copy of online_retail_II"
    WHERE
        field1 <> 'Invoice'
        AND field7 IS NOT NULL AND TRIM(field7) <> ''
        AND field1 NOT LIKE 'C%'
        AND CAST(field4 AS REAL) > 0
        AND CAST(field6 AS REAL) > 0
        AND UPPER(TRIM(field2)) NOT IN (
            'POST', 'D', 'M', 'DOT', 'C2', 'BANK CHARGES', 'AMAZONFEE', 'S', 'CRUK', 'PADS', 'B'
        )
)
SELECT
    invoice_no,
    stock_code,
    description,
    quantity,
    unit_price,
    revenue,
    customer_id,
    country,
    y_part || '-' || substr('0' || m_part, -2) || '-' || substr('0' || d_part, -2)
        || ' ' || substr('0' || time_part, -5) AS invoice_timestamp,
    y_part || '-' || substr('0' || m_part, -2) AS invoice_month
FROM parsed_dates
GROUP BY
    invoice_no,
    stock_code,
    description,
    quantity,
    raw_invoice_date,
    unit_price,
    customer_id,
    country;