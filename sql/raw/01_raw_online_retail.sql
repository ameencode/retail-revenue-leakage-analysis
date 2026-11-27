-- raw.online_retail: Online Retail II loaded exactly as delivered (both Excel sheets).
-- Every source column is TEXT on purpose: no type conversion happens in the raw layer.
-- Types are cast, and bad values caught, in the staging layer.
CREATE TABLE IF NOT EXISTS raw.online_retail (
    invoice TEXT,
    stock_code TEXT,
    description TEXT,
    quantity TEXT,
    invoice_date TEXT,
    price TEXT,
    customer_id TEXT,
    country TEXT,
    -- metadata columns: where each row came from and when it was loaded
    source_sheet TEXT,
    loaded_at TIMESTAMPTZ DEFAULT NOW()
);
