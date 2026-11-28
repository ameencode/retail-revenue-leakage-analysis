-- Test: every customer row must have valid scores and sensible values.
-- Zero rows returned = pass.
SELECT
    customer_id,
    order_count,
    recency_days,
    r_score,
    f_score,
    m_score,
    price_realization
FROM marts.dim_customer
WHERE
    order_count < 1
    OR recency_days < 0
    OR r_score NOT BETWEEN 1 AND 5
    OR f_score NOT BETWEEN 1 AND 5
    OR m_score NOT BETWEEN 1 AND 5
    OR price_realization <= 0
    OR first_order_realization IS NULL;
