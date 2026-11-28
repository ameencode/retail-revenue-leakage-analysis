-- Reconciliation: how raw.online_retail became staging.stg_transactions.

-- 1. Rows in, rows out, rows removed
WITH counts AS (
    SELECT
        (SELECT COUNT(*) FROM raw.online_retail) AS raw_rows,
        (SELECT COUNT(*) FROM staging.stg_transactions) AS staging_rows
)

SELECT
    raw_rows,
    staging_rows,
    raw_rows - staging_rows AS removed_rows
FROM counts;

-- 2. Lines and value by invoice type and line type
SELECT
    invoice_type,
    line_type,
    COUNT(*) AS line_count,
    ROUND(SUM(line_amount), 2) AS total_amount
FROM staging.stg_transactions
GROUP BY invoice_type, line_type
ORDER BY invoice_type, line_type;

-- 3. Codes classified as other_non_product, to review by eye
SELECT
    product_id,
    MIN(product_description) AS example_description,
    COUNT(*) AS line_count
FROM staging.stg_transactions
WHERE line_type = 'other_non_product'
GROUP BY product_id
ORDER BY line_count DESC
LIMIT 30;
