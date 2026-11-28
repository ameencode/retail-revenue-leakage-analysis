-- marts.mart_cohort_retention
-- Retention by first-purchase month (cohort) and first-order discount band.
-- One row per cohort month, band and months since first purchase.
-- retention_rate = customers active that month / customers in the cohort.

DROP TABLE IF EXISTS marts.mart_cohort_retention;

CREATE TABLE marts.mart_cohort_retention AS

WITH customer_months AS (
    -- Every month in which each customer made a normal purchase
    SELECT DISTINCT
        customer_id,
        invoice_month
    FROM marts.fct_transaction_lines
    WHERE is_normal_sale AND customer_id IS NOT NULL
),

cohorts AS (
    SELECT
        customer_id,
        first_order_band,
        DATE_TRUNC('month', first_order_at)::DATE AS cohort_month
    FROM marts.dim_customer
),

cohort_sizes AS (
    SELECT
        cohort_month,
        first_order_band,
        COUNT(*) AS cohort_size
    FROM cohorts
    GROUP BY cohort_month, first_order_band
),

activity AS (
    SELECT
        c.cohort_month,
        c.first_order_band,
        m.customer_id,
        (
            (EXTRACT(YEAR FROM m.invoice_month) * 12 + EXTRACT(MONTH FROM m.invoice_month))
            - (EXTRACT(YEAR FROM c.cohort_month) * 12 + EXTRACT(MONTH FROM c.cohort_month))
        )::INTEGER AS months_since_first
    FROM cohorts AS c
    INNER JOIN customer_months AS m ON c.customer_id = m.customer_id
)

SELECT
    a.cohort_month,
    a.first_order_band,
    a.months_since_first,
    s.cohort_size,
    COUNT(DISTINCT a.customer_id) AS active_customers,
    ROUND(COUNT(DISTINCT a.customer_id)::NUMERIC / s.cohort_size, 4) AS retention_rate
FROM activity AS a
INNER JOIN cohort_sizes AS s
    ON
        a.cohort_month = s.cohort_month
        AND a.first_order_band = s.first_order_band
GROUP BY a.cohort_month, a.first_order_band, a.months_since_first, s.cohort_size
ORDER BY a.cohort_month, a.first_order_band, a.months_since_first;
