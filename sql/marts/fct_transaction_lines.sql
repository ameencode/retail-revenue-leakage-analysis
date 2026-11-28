-- marts.fct_transaction_lines
-- One row per transaction line, with its list price, its price leakage or premium,
-- and the waterfall bucket it belongs to. Leaks are negative (money lost).
-- For normal sales: line_amount = list_amount + price_leakage + price_premium.

DROP TABLE IF EXISTS marts.fct_transaction_lines;

CREATE TABLE marts.fct_transaction_lines AS

WITH lines AS (
    SELECT
        t.line_id,
        t.invoice_id,
        t.invoice_type,
        t.line_type,
        t.product_id,
        t.product_description,
        t.customer_id,
        t.country,
        t.invoiced_at,
        t.invoice_month,
        t.quantity,
        t.unit_price,
        t.line_amount,
        lp.list_price,
        (
            t.invoice_type = 'sale'
            AND t.line_type = 'product'
            AND t.quantity > 0
            AND t.unit_price > 0
        ) AS is_normal_sale
    FROM staging.stg_transactions AS t
    LEFT JOIN intermediate.int_list_price AS lp
        ON
            t.product_id = lp.product_id
            AND t.invoice_month = lp.invoice_month
)

SELECT
    line_id,
    invoice_id,
    invoice_type,
    line_type,
    product_id,
    product_description,
    customer_id,
    country,
    invoiced_at,
    invoice_month,
    quantity,
    unit_price,
    line_amount,
    list_price,
    is_normal_sale,
    CASE
        WHEN is_normal_sale THEN quantity * list_price
        ELSE 0
    END AS list_amount,
    CASE
        WHEN is_normal_sale THEN -quantity * GREATEST(list_price - unit_price, 0)
        ELSE 0
    END AS price_leakage,
    CASE
        WHEN is_normal_sale THEN quantity * GREATEST(unit_price - list_price, 0)
        ELSE 0
    END AS price_premium,
    CASE
        WHEN is_normal_sale THEN 'product_sale'
        WHEN line_type = 'product' AND invoice_type = 'cancellation' THEN 'cancellation'
        WHEN line_type = 'product' THEN 'product_other'
        WHEN line_type IN ('discount', 'fee', 'bad_debt', 'manual_adjustment', 'samples')
            THEN line_type
        WHEN line_type = 'shipping' THEN 'shipping'
        ELSE 'excluded'
    END AS waterfall_bucket
FROM lines;

ALTER TABLE marts.fct_transaction_lines ADD PRIMARY KEY (line_id);

CREATE INDEX idx_fct_lines_month_bucket
ON marts.fct_transaction_lines (invoice_month, waterfall_bucket);

CREATE INDEX idx_fct_lines_customer
ON marts.fct_transaction_lines (customer_id);
