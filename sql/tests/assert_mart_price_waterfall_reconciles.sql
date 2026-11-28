-- Test: the waterfall must account for every pound in staging, month by month.
-- pocket_revenue + shipping_net + excluded_amount must equal the staged line total.
-- Zero rows returned = pass.
WITH staged AS (
    SELECT
        invoice_month,
        SUM(line_amount) AS staged_amount
    FROM staging.stg_transactions
    GROUP BY invoice_month
),

waterfall AS (
    SELECT
        invoice_month,
        pocket_revenue + shipping_net + excluded_amount AS waterfall_amount
    FROM marts.mart_price_waterfall
)

SELECT
    s.staged_amount,
    w.waterfall_amount,
    COALESCE(s.invoice_month, w.invoice_month) AS invoice_month
FROM staged AS s
FULL OUTER JOIN waterfall AS w ON s.invoice_month = w.invoice_month
WHERE ABS(COALESCE(s.staged_amount, 0) - COALESCE(w.waterfall_amount, 0)) > 0.01;
