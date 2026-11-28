-- The full-period price waterfall, one row per step, with each step as a % of list revenue.

WITH totals AS (
    SELECT
        SUM(list_revenue) AS list_revenue,
        SUM(price_leakage) AS price_leakage,
        SUM(price_premium) AS price_premium,
        SUM(product_other) AS product_other,
        SUM(cancellations) AS cancellations,
        SUM(discounts) AS discounts,
        SUM(fees) AS fees,
        SUM(bad_debt) AS bad_debt,
        SUM(manual_adjustments) AS manual_adjustments,
        SUM(samples) AS samples,
        SUM(pocket_revenue) AS pocket_revenue,
        SUM(estimated_cogs) AS estimated_cogs,
        SUM(contribution_margin) AS contribution_margin
    FROM marts.mart_price_waterfall
)

SELECT
    s.step_order,
    s.step,
    ROUND(s.amount, 0) AS amount_gbp,
    ROUND(100 * s.amount / t.list_revenue, 1) AS pct_of_list_revenue
FROM totals AS t
CROSS JOIN
    LATERAL (
        VALUES
        (1, 'List revenue', t.list_revenue),
        (2, 'Price leakage (below list)', t.price_leakage),
        (3, 'Price premium (above list)', t.price_premium),
        (4, 'Other product lines', t.product_other),
        (5, 'Cancellations & returns', t.cancellations),
        (6, 'Explicit discounts', t.discounts),
        (7, 'Third-party fees', t.fees),
        (8, 'Bad debt', t.bad_debt),
        (9, 'Manual adjustments', t.manual_adjustments),
        (10, 'Samples', t.samples),
        (11, 'Pocket revenue', t.pocket_revenue),
        (12, 'Estimated COGS (60%)', t.estimated_cogs),
        (13, 'Contribution margin', t.contribution_margin)
    ) AS s (step_order, step, amount)
ORDER BY s.step_order;
