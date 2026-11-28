-- staging.stg_transactions
-- UK adapter: maps raw.online_retail (Online Retail II) to the standard transaction contract.
-- Steps:
--   1. Remove rows copied into both Excel sheets (the 1-9 Dec 2010 overlap),
--      while keeping genuine repeated lines inside a sheet.
--   2. Cast every column from TEXT to its real type. A value that cannot be cast stops the build.
--   3. Clean text: trim spaces, upper-case codes, tidy customer IDs.
--   4. Classify each line by invoice type and line type.

DROP TABLE IF EXISTS staging.stg_transactions;

CREATE TABLE staging.stg_transactions AS

WITH hashed AS (
    -- A fingerprint (hash) for each row, built from all 8 source columns.
    -- COALESCE replaces NULLs with a marker so that NULLs are not skipped.
    SELECT
        invoice,
        stock_code,
        description,
        quantity,
        invoice_date,
        price,
        customer_id,
        country,
        source_sheet,
        MD5(CONCAT_WS(
            '|',
            COALESCE(invoice, '<null>'),
            COALESCE(stock_code, '<null>'),
            COALESCE(description, '<null>'),
            COALESCE(quantity, '<null>'),
            COALESCE(invoice_date, '<null>'),
            COALESCE(price, '<null>'),
            COALESCE(customer_id, '<null>'),
            COALESCE(country, '<null>')
        )) AS row_hash
    FROM raw.online_retail
),

numbered AS (
    -- Number identical rows within each sheet: 1st copy, 2nd copy, ...
    SELECT
        invoice,
        stock_code,
        description,
        quantity,
        invoice_date,
        price,
        customer_id,
        country,
        source_sheet,
        row_hash,
        ROW_NUMBER() OVER (
            PARTITION BY source_sheet, row_hash
            ORDER BY row_hash
        ) AS copy_number
    FROM hashed
),

newer_sheet_keys AS (
    -- Every (fingerprint, copy number) present in the 2010-2011 sheet
    SELECT
        row_hash,
        copy_number
    FROM numbered
    WHERE source_sheet = 'Year 2010-2011'
),

deduplicated AS (
    -- Keep every row from the 2010-2011 sheet, plus the rows from the
    -- 2009-2010 sheet that have no identical copy in the 2010-2011 sheet.
    SELECT
        n.invoice,
        n.stock_code,
        n.description,
        n.quantity,
        n.invoice_date,
        n.price,
        n.customer_id,
        n.country,
        n.source_sheet
    FROM numbered AS n
    LEFT JOIN newer_sheet_keys AS k
        ON
            n.row_hash = k.row_hash
            AND n.copy_number = k.copy_number
            AND n.source_sheet = 'Year 2009-2010'
    WHERE k.row_hash IS NULL
),

typed AS (
    -- Cast text to real types and clean the values
    SELECT
        UPPER(TRIM(invoice)) AS invoice_id,
        UPPER(TRIM(stock_code)) AS product_id,
        NULLIF(TRIM(description), '') AS product_description,
        quantity::INTEGER AS quantity,
        price::NUMERIC AS unit_price,
        invoice_date::TIMESTAMP AS invoiced_at,
        NULLIF(SPLIT_PART(TRIM(customer_id), '.', 1), '') AS customer_id,
        TRIM(country) AS country,
        source_sheet
    FROM deduplicated
)

SELECT
    ROW_NUMBER() OVER (
        ORDER BY invoiced_at, invoice_id, product_id, quantity, unit_price
    ) AS line_id,
    invoice_id,
    product_id,
    product_description,
    quantity,
    unit_price,
    quantity * unit_price AS line_amount,
    invoiced_at,
    DATE_TRUNC('month', invoiced_at)::DATE AS invoice_month,
    customer_id,
    country,
    CASE
        WHEN invoice_id LIKE 'C%' THEN 'cancellation'
        WHEN invoice_id LIKE 'A%' THEN 'adjustment'
        ELSE 'sale'
    END AS invoice_type,
    CASE
        WHEN product_id IN ('POST', 'DOT', 'C2') THEN 'shipping'
        WHEN product_id = 'D' THEN 'discount'
        WHEN product_id IN ('AMAZONFEE', 'BANK CHARGES', 'CRUK') THEN 'fee'
        WHEN product_id IN ('M', 'ADJUST', 'ADJUST2') THEN 'manual_adjustment'
        WHEN product_id = 'B' THEN 'bad_debt'
        WHEN product_id = 'S' THEN 'samples'
        WHEN product_id LIKE 'GIFT_0001%' THEN 'gift_voucher'
        WHEN product_id LIKE 'TEST%' THEN 'test'
        WHEN
            product_id ~ '^[0-9]{5}'
            OR product_id ~ '^(DCGS|SP)'
            OR product_id = 'PADS'
            THEN 'product'
        ELSE 'other_non_product'
    END AS line_type,
    source_sheet
FROM typed;

-- Primary key: proves every line_id is unique and speeds up joins
ALTER TABLE staging.stg_transactions ADD PRIMARY KEY (line_id);

-- Indexes on the columns later models filter and join on
CREATE INDEX idx_stg_transactions_product_month
ON staging.stg_transactions (product_id, invoice_month);

CREATE INDEX idx_stg_transactions_customer
ON staging.stg_transactions (customer_id);
