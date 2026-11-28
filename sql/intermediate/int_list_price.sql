-- intermediate.int_list_price
-- List price of each product in each month = the unit price it sold at most often.
-- Ties go to the higher price, because the list price is the undiscounted one.
-- Only normal product sales count: sale invoices, positive quantity, positive price.

DROP TABLE IF EXISTS intermediate.int_list_price;

CREATE TABLE intermediate.int_list_price AS

SELECT
    product_id,
    invoice_month,
    MODE() WITHIN GROUP (ORDER BY unit_price DESC) AS list_price,
    MIN(unit_price) AS min_price,
    MAX(unit_price) AS max_price,
    COUNT(DISTINCT unit_price) AS distinct_prices,
    COUNT(*) AS sale_lines
FROM staging.stg_transactions
WHERE
    invoice_type = 'sale'
    AND line_type = 'product'
    AND quantity > 0
    AND unit_price > 0
GROUP BY product_id, invoice_month;

-- One list price per product per month, enforced by the database
ALTER TABLE intermediate.int_list_price ADD PRIMARY KEY (product_id, invoice_month);
