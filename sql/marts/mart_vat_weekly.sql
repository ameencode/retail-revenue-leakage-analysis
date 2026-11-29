-- marts.mart_vat_weekly
-- Weekly UK units for retail-like (anonymous) and wholesale-like (registered) orders
-- around the 4 Jan 2011 VAT rise (17.5% -> 20%), labelled by analysis period.
-- Used for the H5 difference-in-differences.

DROP TABLE IF EXISTS marts.mart_vat_weekly;

CREATE TABLE marts.mart_vat_weekly AS

WITH weekly AS (
    SELECT
        DATE_TRUNC('week', invoiced_at)::DATE AS week_start,
        CASE
            WHEN customer_id IS NULL THEN 'retail-like'
            ELSE 'wholesale-like'
        END AS customer_group,
        SUM(quantity) AS units,
        SUM(line_amount) AS revenue,
        COUNT(DISTINCT invoice_id) AS orders
    FROM marts.fct_transaction_lines
    WHERE
        is_normal_sale
        AND country = 'United Kingdom'
        AND invoiced_at >= DATE '2010-10-04'
        AND invoiced_at < DATE '2011-02-28'
    GROUP BY week_start, customer_group
)

SELECT
    week_start,
    customer_group,
    units,
    revenue,
    orders,
    CASE
        WHEN week_start < DATE '2010-11-29' THEN 'before'
        WHEN week_start < DATE '2010-12-27' THEN 'pull_forward'
        WHEN week_start >= DATE '2011-01-03' THEN 'after'
        ELSE 'excluded'
    END AS period
FROM weekly;
