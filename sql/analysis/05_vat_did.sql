-- H5: difference-in-differences of average weekly units around the Jan 2011 VAT rise.
-- Rows: each customer group's % change, then retail minus wholesale (the DiD, in % points).

WITH period_avg AS (
    SELECT
        customer_group,
        period,
        AVG(units) AS avg_weekly_units
    FROM marts.mart_vat_weekly
    WHERE period IN ('before', 'pull_forward', 'after')
    GROUP BY customer_group, period
),

changes AS (
    SELECT
        customer_group,
        MAX(avg_weekly_units) FILTER (WHERE period = 'before') AS before_units,
        MAX(avg_weekly_units) FILTER (WHERE period = 'pull_forward') AS pull_forward_units,
        MAX(avg_weekly_units) FILTER (WHERE period = 'after') AS after_units
    FROM period_avg
    GROUP BY customer_group
),

pct AS (
    SELECT
        customer_group,
        before_units,
        pull_forward_units,
        after_units,
        100.0 * (pull_forward_units / before_units - 1) AS pct_pull_forward,
        100.0 * (after_units / before_units - 1) AS pct_after
    FROM changes
)

SELECT
    customer_group AS row_label,
    ROUND(before_units, 0) AS before_weekly_units,
    ROUND(pull_forward_units, 0) AS pull_forward_weekly_units,
    ROUND(after_units, 0) AS after_weekly_units,
    ROUND(pct_pull_forward, 1) AS pct_change_pull_forward,
    ROUND(pct_after, 1) AS pct_change_after
FROM pct

UNION ALL

SELECT
    'DiD: retail minus wholesale (pp)' AS row_label,
    NULL AS before_weekly_units,
    NULL AS pull_forward_weekly_units,
    NULL AS after_weekly_units,
    ROUND(
        MAX(pct_pull_forward) FILTER (WHERE customer_group = 'retail-like')
        - MAX(pct_pull_forward) FILTER (WHERE customer_group = 'wholesale-like'),
        1
    ) AS pct_change_pull_forward,
    ROUND(
        MAX(pct_after) FILTER (WHERE customer_group = 'retail-like')
        - MAX(pct_after) FILTER (WHERE customer_group = 'wholesale-like'),
        1
    ) AS pct_change_after
FROM pct;
