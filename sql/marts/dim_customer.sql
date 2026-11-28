-- marts.dim_customer
-- One row per identified customer with at least one normal sale:
-- RFM scores and segment, price realization, and how discounted their first order was.
-- Feeds hypotheses H1 (leakage concentration) and H4 (discounted acquisition).

DROP TABLE IF EXISTS marts.dim_customer;

CREATE TABLE marts.dim_customer AS

WITH snapshot AS (
    -- RFM is measured as of the day after the last transaction in the data
    SELECT MAX(invoiced_at)::DATE + 1 AS snapshot_date
    FROM marts.fct_transaction_lines
),

customer_totals AS (
    SELECT
        customer_id,
        MIN(invoiced_at) FILTER (WHERE is_normal_sale) AS first_order_at,
        MAX(invoiced_at) FILTER (WHERE is_normal_sale) AS last_order_at,
        COUNT(DISTINCT invoice_id) FILTER (WHERE is_normal_sale) AS order_count,
        SUM(line_amount) FILTER (WHERE is_normal_sale) AS sales_revenue,
        SUM(list_amount) AS list_revenue,
        SUM(price_leakage) AS price_leakage,
        SUM(price_premium) AS price_premium,
        COALESCE(SUM(line_amount) FILTER (WHERE waterfall_bucket = 'cancellation'), 0)
            AS cancelled_amount
    FROM marts.fct_transaction_lines
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
    HAVING COUNT(*) FILTER (WHERE is_normal_sale) > 0
),

invoices AS (
    -- One row per customer invoice of normal sales
    SELECT
        customer_id,
        invoice_id,
        MIN(invoiced_at) AS invoiced_at,
        SUM(line_amount) AS invoice_revenue,
        SUM(list_amount) AS invoice_list_revenue
    FROM marts.fct_transaction_lines
    WHERE is_normal_sale AND customer_id IS NOT NULL
    GROUP BY customer_id, invoice_id
),

ranked_invoices AS (
    SELECT
        customer_id,
        invoice_revenue,
        invoice_list_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY invoiced_at, invoice_id
        ) AS invoice_rank
    FROM invoices
),

first_invoice AS (
    -- Price realization of each customer's first order: actual / list
    SELECT
        customer_id,
        invoice_revenue / invoice_list_revenue AS first_order_realization
    FROM ranked_invoices
    WHERE invoice_rank = 1
),

scored AS (
    SELECT
        c.customer_id,
        c.first_order_at,
        c.last_order_at,
        c.order_count,
        c.sales_revenue,
        c.list_revenue,
        c.price_leakage,
        c.price_premium,
        c.cancelled_amount,
        f.first_order_realization,
        c.sales_revenue + c.cancelled_amount AS net_revenue,
        c.sales_revenue / c.list_revenue AS price_realization,
        s.snapshot_date - c.last_order_at::DATE AS recency_days,
        NTILE(5) OVER (ORDER BY s.snapshot_date - c.last_order_at::DATE DESC) AS r_score,
        NTILE(5) OVER (ORDER BY c.order_count) AS f_score,
        NTILE(5) OVER (ORDER BY c.sales_revenue + c.cancelled_amount) AS m_score
    FROM customer_totals AS c
    INNER JOIN first_invoice AS f ON c.customer_id = f.customer_id
    CROSS JOIN snapshot AS s
)

SELECT
    customer_id,
    first_order_at,
    last_order_at,
    order_count,
    sales_revenue,
    list_revenue,
    price_leakage,
    price_premium,
    cancelled_amount,
    net_revenue,
    price_realization,
    first_order_realization,
    recency_days,
    r_score,
    f_score,
    m_score,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal'
        WHEN r_score >= 4 AND f_score <= 2 THEN 'New or occasional'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At risk'
        WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost'
        ELSE 'Needs attention'
    END AS rfm_segment,
    CASE
        WHEN first_order_realization >= 0.95 THEN 'near list'
        WHEN first_order_realization >= 0.85 THEN 'moderate discount'
        ELSE 'heavy discount'
    END AS first_order_band
FROM scored;

ALTER TABLE marts.dim_customer ADD PRIMARY KEY (customer_id);
