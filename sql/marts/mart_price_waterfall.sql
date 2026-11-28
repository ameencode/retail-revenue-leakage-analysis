-- marts.mart_price_waterfall
-- Monthly pocket-price waterfall: from revenue at list price down to pocket revenue
-- and an estimated contribution margin. Leaks are negative (money lost).
-- Shipping and excluded lines sit outside pocket revenue but are kept for reconciliation.

DROP TABLE IF EXISTS marts.mart_price_waterfall;

CREATE TABLE marts.mart_price_waterfall AS

WITH params AS (
    -- Assumed cost of goods as a share of list revenue (no cost data in the source)
    SELECT 0.60 AS cogs_rate
),

monthly AS (
    SELECT
        invoice_month,
        SUM(list_amount) AS list_revenue,
        SUM(price_leakage) AS price_leakage,
        SUM(price_premium) AS price_premium,
        COALESCE(SUM(line_amount) FILTER (WHERE waterfall_bucket = 'product_other'), 0)
            AS product_other,
        COALESCE(SUM(line_amount) FILTER (WHERE waterfall_bucket = 'cancellation'), 0)
            AS cancellations,
        COALESCE(SUM(line_amount) FILTER (WHERE waterfall_bucket = 'discount'), 0)
            AS discounts,
        COALESCE(SUM(line_amount) FILTER (WHERE waterfall_bucket = 'fee'), 0)
            AS fees,
        COALESCE(SUM(line_amount) FILTER (WHERE waterfall_bucket = 'bad_debt'), 0)
            AS bad_debt,
        COALESCE(SUM(line_amount) FILTER (WHERE waterfall_bucket = 'manual_adjustment'), 0)
            AS manual_adjustments,
        COALESCE(SUM(line_amount) FILTER (WHERE waterfall_bucket = 'samples'), 0)
            AS samples,
        COALESCE(SUM(line_amount) FILTER (WHERE waterfall_bucket = 'shipping'), 0)
            AS shipping_net,
        COALESCE(SUM(line_amount) FILTER (WHERE waterfall_bucket = 'excluded'), 0)
            AS excluded_amount
    FROM marts.fct_transaction_lines
    GROUP BY invoice_month
),

with_pocket AS (
    SELECT
        *,
        list_revenue
        + price_leakage
        + price_premium
        + product_other
        + cancellations
        + discounts
        + fees
        + bad_debt
        + manual_adjustments
        + samples AS pocket_revenue
    FROM monthly
)

SELECT
    w.invoice_month,
    w.list_revenue,
    w.price_leakage,
    w.price_premium,
    w.product_other,
    w.cancellations,
    w.discounts,
    w.fees,
    w.bad_debt,
    w.manual_adjustments,
    w.samples,
    w.pocket_revenue,
    -p.cogs_rate * w.list_revenue AS estimated_cogs,
    w.pocket_revenue - p.cogs_rate * w.list_revenue AS contribution_margin,
    w.shipping_net,
    w.excluded_amount
FROM with_pocket AS w
CROSS JOIN params AS p
ORDER BY w.invoice_month;
