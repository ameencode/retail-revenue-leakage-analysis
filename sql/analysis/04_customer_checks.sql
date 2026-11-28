-- First look at the customer models: segments, H1 and H4.

-- 1. RFM segments: how many customers, and how much revenue, in each
SELECT
    rfm_segment,
    COUNT(*) AS customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_customers,
    ROUND(SUM(net_revenue), 0) AS net_revenue,
    ROUND(100.0 * SUM(net_revenue) / SUM(SUM(net_revenue)) OVER (), 1) AS pct_revenue,
    ROUND(AVG(price_realization), 3) AS avg_price_realization
FROM marts.dim_customer
GROUP BY rfm_segment
ORDER BY net_revenue DESC;

-- 2. H1: share of below-list leakage that comes from the top 20% of customers
WITH ranked AS (
    SELECT
        -price_leakage AS leakage,
        ROW_NUMBER() OVER (ORDER BY price_leakage) AS leakage_rank,
        COUNT(*) OVER () AS total_customers
    FROM marts.dim_customer
)

SELECT
    ROUND(
        100.0 * SUM(leakage) FILTER (WHERE leakage_rank <= 0.2 * total_customers)
        / SUM(leakage),
        1
    ) AS pct_leakage_from_top_20pct_customers
FROM ranked;

-- 3. H4: share of each band still buying in month 3 and month 6
-- (only cohorts that started early enough to be observed for 6 months)
SELECT
    first_order_band,
    ROUND(
        SUM(active_customers) FILTER (WHERE months_since_first = 3)::NUMERIC
        / SUM(cohort_size) FILTER (WHERE months_since_first = 0),
        3
    ) AS active_in_month_3,
    ROUND(
        SUM(active_customers) FILTER (WHERE months_since_first = 6)::NUMERIC
        / SUM(cohort_size) FILTER (WHERE months_since_first = 0),
        3
    ) AS active_in_month_6,
    SUM(cohort_size) FILTER (WHERE months_since_first = 0) AS customers
FROM marts.mart_cohort_retention
WHERE cohort_month <= DATE '2011-05-01'
GROUP BY first_order_band
ORDER BY first_order_band;
