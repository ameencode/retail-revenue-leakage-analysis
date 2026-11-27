-- Raw profile of raw.online_retail: what is in the data before any cleaning.

-- 1. Date range of each sheet (invoice_date is text in ISO format, so MIN/MAX sort correctly)
SELECT
    source_sheet,
    MIN(invoice_date) AS first_date,
    MAX(invoice_date) AS last_date
FROM raw.online_retail
GROUP BY source_sheet
ORDER BY source_sheet;

-- 2. Rows that appear identically in BOTH sheets (the December 2010 overlap)
WITH sheet_2009_2010 AS (
    SELECT
        invoice,
        stock_code,
        description,
        quantity,
        invoice_date,
        price,
        customer_id,
        country
    FROM raw.online_retail
    WHERE source_sheet = 'Year 2009-2010'
),

sheet_2010_2011 AS (
    SELECT
        invoice,
        stock_code,
        description,
        quantity,
        invoice_date,
        price,
        customer_id,
        country
    FROM raw.online_retail
    WHERE source_sheet = 'Year 2010-2011'
)

SELECT COUNT(*) AS rows_in_both_sheets
FROM (
    SELECT
        invoice,
        stock_code,
        description,
        quantity,
        invoice_date,
        price,
        customer_id,
        country
    FROM sheet_2009_2010
    INTERSECT
    SELECT
        invoice,
        stock_code,
        description,
        quantity,
        invoice_date,
        price,
        customer_id,
        country
    FROM sheet_2010_2011
) AS overlap;

-- 3. Missing customer IDs, cancellations, and non-product stock codes
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS rows_without_customer,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE customer_id IS NULL) / COUNT(*), 1
    ) AS pct_without_customer,
    COUNT(*) FILTER (WHERE invoice LIKE 'C%') AS cancellation_rows,
    COUNT(*) FILTER (
        WHERE stock_code IN ('POST', 'DOT', 'D', 'M', 'AMAZONFEE', 'BANK CHARGES')
    ) AS fee_or_adjustment_rows
FROM raw.online_retail;
