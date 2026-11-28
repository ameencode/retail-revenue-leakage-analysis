-- Test: every staged line must have the fields the engine depends on.
-- Zero rows returned = pass.
SELECT
    line_id,
    invoice_id,
    product_id,
    quantity,
    unit_price,
    invoiced_at
FROM staging.stg_transactions
WHERE
    invoice_id IS NULL
    OR product_id IS NULL
    OR quantity IS NULL
    OR unit_price IS NULL
    OR invoiced_at IS NULL;
