# Findings log

## Phase 3 (SQL modeling)
- Price waterfall: list revenue £21.34M → pocket revenue £18.47M (86.6%) → contribution margin £5.67M (26.6%, at assumed 60% COGS)
- Price leakage (below list) £2.78M = 13.0% of list revenue, ~69% of all gross leakage; cancellations £0.72M (3.4%); fees £0.26M (1.2%); bad debt £0.15M (0.7%)
- Champions: 24.9% of customers, 70.3% of net revenue, lowest price realization (0.944)
- H1: top 20% of customers = 94.8% of below-list leakage (to test vs their share of list revenue)
- H4: heavily discounted first orders retain BETTER (24.9% vs 20.7% at month 6); likely confounded by wholesale buyers (to test in Phase 5)
- 42 named countries + "Unspecified" (country not recorded for some orders)
- Thin list prices: some product-months have only 2–3 sale lines, so one sale can set the list price (e.g. £16.13 mug). Flag and test sensitivity in Phase 5
- Wholesale/retail rule: anonymous invoices are retail-like (median 39 units, £184) vs registered (154 units, £303). H5 uses anonymous vs registered; H4 uses order-size quartiles among registered customers
- Price bands: 93% of lines sell at/above list. Below-50%-of-list lines = 1.4% of lines but £1.37M (49.5%) of price leakage (clearance + thin list prices). 80–100% band = £0.82M (29.6%), likely wholesale volume tiers