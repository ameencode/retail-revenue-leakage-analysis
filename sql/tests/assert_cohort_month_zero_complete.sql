-- Test: in month 0 (the first purchase), every cohort member is active by definition.
-- Zero rows returned = pass.
SELECT
    cohort_month,
    first_order_band,
    cohort_size,
    active_customers
FROM marts.mart_cohort_retention
WHERE
    months_since_first = 0
    AND active_customers <> cohort_size;
