-- Test: every product must have exactly one non-empty category.
-- Zero rows returned = pass.
SELECT
    product_id,
    description,
    category
FROM intermediate.int_product_category
WHERE category IS NULL OR category = '';
