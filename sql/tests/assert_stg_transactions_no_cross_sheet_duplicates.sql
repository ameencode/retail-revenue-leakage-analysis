-- Test: no line may appear in staging from BOTH sheets (same content, same copy number).
-- Zero rows returned = pass.
WITH hashed AS (
    SELECT
        source_sheet,
        MD5(CONCAT_WS(
            '|',
            invoice_id,
            product_id,
            COALESCE(product_description, '<null>'),
            quantity,
            invoiced_at,
            unit_price,
            COALESCE(customer_id, '<null>'),
            COALESCE(country, '<null>')
        )) AS row_hash
    FROM staging.stg_transactions
),

numbered AS (
    SELECT
        source_sheet,
        row_hash,
        ROW_NUMBER() OVER (
            PARTITION BY source_sheet, row_hash
            ORDER BY row_hash
        ) AS copy_number
    FROM hashed
)

SELECT
    row_hash,
    copy_number
FROM numbered
GROUP BY row_hash, copy_number
HAVING COUNT(DISTINCT source_sheet) > 1;
