-- Test: every list price must be positive and lie within that month's price range.
-- Zero rows returned = pass.
SELECT
    product_id,
    invoice_month,
    list_price,
    min_price,
    max_price
FROM intermediate.int_list_price
WHERE
    list_price <= 0
    OR list_price < min_price
    OR list_price > max_price;
