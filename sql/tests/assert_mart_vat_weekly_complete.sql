-- Test: every analysed week must have a row for both customer groups.
-- A missing week would silently distort the period averages. Zero rows returned = pass.
SELECT
    week_start,
    COUNT(*) AS groups_present
FROM marts.mart_vat_weekly
WHERE period <> 'excluded'
GROUP BY week_start
HAVING COUNT(*) <> 2;
