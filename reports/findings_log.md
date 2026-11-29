# Findings log

## Phase 3 (SQL modeling)
- Price waterfall: list revenue £21.34M → pocket revenue £18.47M (86.6%) → contribution margin £5.67M (26.6%, at assumed 60% COGS)
- Price leakage (below list) £2.78M = 13.0% of list revenue, ~69% of all gross leakage; cancellations £0.72M (3.4%); fees £0.26M (1.2%); bad debt £0.15M (0.7%)
- Champions: 24.9% of customers, 70.3% of net revenue, lowest price realization (0.944)
- First look at H1: top 20% of customers = 94.8% of below-list leakage
- First look at H4: heavily discounted first orders retain BETTER (24.9% vs 20.7% at month 6); likely confounded by wholesale buyers
- 5,942 customer IDs; 5,852 with at least one normal purchase (90 appear only on cancellations)

## Phase 4 (EDA)
- 42 named countries + "Unspecified" (country not recorded for some orders); UK ≈ 83% of list revenue
- Strong seasonality: revenue peaks each November (~£1.4M at list), dips Feb–Apr
- Price leakage rate fell from 15–30% of list revenue in 2010 to a stable 8–10% in 2011
- Aug 2010 leakage spike = one clearance invoice (518505, customer 14277, France): thousands of units at £0.08–0.42 vs list £0.65–16.13
- Thin list prices: some product-months have only 2–3 sale lines, so one sale can set the list price (e.g. £16.13 mug)
- Price bands: 93% of lines sell at/above list. Below-50%-of-list lines = 1.4% of lines but £1.37M (49.5%) of price leakage (clearance + thin list prices). 80–100% band = £0.82M (29.6%), likely wholesale volume tiers
- Prices appear to exclude VAT (no ~2% jump in Jan 2010 / Jan 2011); price reviews happen each January
- No natural wholesale/retail split in order size (one peak, median 144 units/order)
- Wholesale/retail rule: anonymous invoices are retail-like (median 39 units, £184) vs registered (154 units, £303). H5 uses anonymous vs registered; H4 uses order-size quartiles among registered customers

## Phase 5 (hypothesis tests)
- H1 SUPPORTED (robust): top 20% of customers = ~95% of leakage vs ~70% of list revenue; leakage rate 18.2% vs 2.6% (7×). Holds excluding clearance and thin list prices
- Leakage is almost all in registered accounts (~£2.76M of £2.78M); anonymous retail pays ~list
- Price leakage range: £2.2M–£2.8M depending on thin-list-price treatment
- Top 10 accounts = £1.33M (~48% of all price leakage), in three types:
  - Clearance buyers (1–8 orders, 77–93% leakage rate): 14277 France, 13902 Denmark, 13687 UK, 18052 UK = ~£639k
  - Regular accounts on deep discounts (82–145 orders, 34–38% leakage rate): 18102, 13694, 14298 (all UK) = ~£521k
  - Large accounts on volume tiers (60–145 orders, 12–16% leakage rate): 14646 Netherlands, 14156 EIRE, 17511 UK = ~£174k
  - H2 SUPPORTED (concentration): top 20% of products = 94.5% of cancelled value (vs 69.9% of sales); top 20% of customers = 96.7% (vs 64.3%); cancellation rates 7× and 16× the rest
- H2 SUPPORTED (prediction): logistic regression, train < Apr 2011, test Apr–Sep 2011: top 10% flagged cancelled 64.2% vs 22.7% average, lift 2.83, catches 28.3% of cancelled orders. Strongest driver: prior cancellations (OR 2.40); order value OR 1.52
- Two order-entry reversals (Little Birdie £168k, Ceramic Storage Jar £77k) = ~£246k (34%) of £720k product cancellations; underlying cancellations ≈ £474k
- Cancellation label is an approximation (same customer + same product within 90 days)
- H3 NOT SUPPORTED: all categories elastic (−1.45 Seasonal to −1.88 Fashion), every 95% CI below −1, all CIs overlap. 10% list price rise ≈ 15–17% volume loss → revenue falls
- Revenue vs profit: at elasticity ≈ −1.6, a 10% price rise raises contribution margin if COGS > ~39% of price (≈ +7% at assumed 60% COGS); depends on unknown true costs → simulator slider
- Product categories built in SQL from description keywords (int_product_category): 4,757 products, "Other" = 25% of list revenue
- H4 SUPPORTED (robust): raw data shows the opposite (heavy-discount starters 62.0% vs near-list 59.7% retained), confounded by size (heavy discounts 2× more common in largest first orders; large buyers retain ~70% vs ~52%) and acquisition timing (heavier 2010 discounting; left-censored early cohorts). Controlling for first-order size + acquisition quarter: heavy discount OR 0.72 (CI 0.59–0.89, p = 0.002), ≈ 8pp lower 6-month retention. Stable across 4 size controls (OR 0.72–0.73). Moderate discount not significant (OR 0.87, p = 0.078)

## Phase 6 (experimentation)
- H5 NOT SUPPORTED: after VAT rise, retail fell LESS than wholesale (−36.4% vs −51.1%; DiD +14.8pp; log DiD +52%, p = 0.157). Pull-forward DiD +62.3pp (log +189%, p = 0.007) but explained by seasonality: retail spikes in early Nov (gift shopping), wholesale declines from Oct. Parallel trends violated, so DiD cannot isolate VAT
- Seasonal calendars differ by customer type: retail peaks Nov–Dec, wholesale stocks up Sep–Nov
- A/B test 1 (acquisition discount cap, from H4): NOT FEASIBLE — 137 new customers/month, 37 eligible; detecting an 8pp retention uplift needs 1,082 customers ≈ 29 months enrolment + 6 months follow-up
- A/B test 2 (discount approval on existing accounts, from H1): FEASIBLE NOW — 1,326 eligible accounts (mean realization 0.879, SD 0.08); 2pp MDE needs 504; randomize all 1,326 → MDE ≈ 1.2pp; 3-month test