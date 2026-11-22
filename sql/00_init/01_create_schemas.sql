-- raw: source data loaded as it is, not modified; the rebuild-from point
CREATE SCHEMA IF NOT EXISTS raw;

-- staging: cleaned copies of raw tables (typed columns, clear names)
CREATE SCHEMA IF NOT EXISTS staging;

-- intermediate: reusable building blocks shared by marts (e.g. list price per product-month)
CREATE SCHEMA IF NOT EXISTS intermediate;

-- marts: final business-ready tables used by Tableau, the app, and the analysis
CREATE SCHEMA IF NOT EXISTS marts;
