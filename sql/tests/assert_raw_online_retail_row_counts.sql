-- Test: raw.online_retail must contain exactly the rows in the source Excel file.
-- Rule for every file in sql/tests/: the query must return ZERO rows to pass.
-- Any row returned is a failure, showing which sheet is wrong and by how much.
WITH expected AS (
    SELECT
        'Year 2009-2010' AS source_sheet,
        525461 AS expected_rows
    UNION ALL
    SELECT
        'Year 2010-2011' AS source_sheet,
        541910 AS expected_rows
),

actual AS (
    SELECT
        source_sheet,
        COUNT(*) AS actual_rows
    FROM raw.online_retail
    GROUP BY source_sheet
)

SELECT
    e.source_sheet,
    e.expected_rows,
    COALESCE(a.actual_rows, 0) AS actual_rows
FROM expected AS e
LEFT JOIN actual AS a ON e.source_sheet = a.source_sheet
WHERE COALESCE(a.actual_rows, 0) <> e.expected_rows;
