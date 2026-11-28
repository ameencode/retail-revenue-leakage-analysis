-- Checks on intermediate.int_list_price and a first estimate of price leakage.

-- 1. How often does a product sell at more than one price in the same month?
SELECT
    CASE
        WHEN distinct_prices >= 4 THEN '4+'
        ELSE distinct_prices::TEXT
    END AS prices_in_month,
    COUNT(*) AS product_months
FROM intermediate.int_list_price
GROUP BY prices_in_month
ORDER BY prices_in_month;

-- 2. Revenue at list price vs actual revenue for normal product sales.
-- Self-check: revenue_at_list_price - below_list_leakage + above_list_premium = actual_revenue
SELECT
    ROUND(SUM(t.quantity * lp.list_price), 2) AS revenue_at_list_price,
    ROUND(SUM(t.quantity * GREATEST(lp.list_price - t.unit_price, 0)), 2)
        AS below_list_leakage,
    ROUND(SUM(t.quantity * GREATEST(t.unit_price - lp.list_price, 0)), 2)
        AS above_list_premium,
    ROUND(SUM(t.line_amount), 2) AS actual_revenue
FROM staging.stg_transactions AS t
INNER JOIN intermediate.int_list_price AS lp
    ON
        t.product_id = lp.product_id
        AND t.invoice_month = lp.invoice_month
WHERE
    t.invoice_type = 'sale'
    AND t.line_type = 'product'
    AND t.quantity > 0
    AND t.unit_price > 0;
