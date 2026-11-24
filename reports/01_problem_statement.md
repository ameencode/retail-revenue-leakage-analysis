# Problem Statement: Retail Revenue Leakage Analysis

*Status: draft v1, November 2026*

---

## 1. Client context

For this case study, the client is a UK-based online retailer of giftware and homeware that sells to both wholesale buyers and individual consumers in [N] countries. Between December 2009 and December 2011 it processed about 1 million invoice lines and generated £[X] in gross revenue.

The analysis is built as a **reusable revenue-leakage engine**: any retailer whose transaction data can be mapped to a standard schema can run the same pipeline. The UK retailer is the first client. A separate **Saudi market module** uses SAMA point-of-sale and GASTAT CPI data to measure how Saudi consumer spending responded when VAT rose from 5% to 15% in July 2020, so the engine's pricing recommendations can be adapted for retailers in KSA.

---

## 2. Problem statement

**Situation:** The client sells high volumes to a mix of wholesale and retail customers, and headline revenue looks healthy, with strong seasonal peaks before Christmas.

**Complication:** A share of gross revenue never reaches the bottom line. It leaks through sales below list price, explicit discounts, cancellations and returns, and third-party fees. Two VAT increases (January 2010 and January 2011) added pressure on consumer prices. Management cannot see how large each leak is, where it comes from, or which leaks can be recovered. *[To confirm in Phase 4: size and trend of leakage over time.]*

**Question:** How much revenue does the client lose between list price and pocket price, which customers, products and economic conditions drive that loss, and which three actions would recover the most margin?

---

## 3. Solution design

| Component | Data | Output |
|---|---|---|
| Leakage engine | Any retailer, mapped to a standard data contract | Price waterfall and leakage by type, customer and product, all as SQL marts |
| Client case | UK Online Retail II (transaction level) | Diagnosis, price elasticity, UK VAT natural experiments, return-risk model, recommendations |
| Saudi market module | SAMA weekly POS spending, GASTAT CPI (sector level) | Sector-level response to the 2020 VAT shock and a price-shock playbook for KSA retailers |

The engine diagnoses, the client case proves it on real transactions, and the Saudi module adapts the recommendations to KSA market conditions. Saudi findings are not used to make claims about the UK client, and the two VAT events are compared on direction only.

---

## 4. Stakeholders and decisions

| Stakeholder | Their question | Decision this project informs |
|---|---|---|
| CFO | How much margin is leaking, and where? | Margin recovery targets and priorities |
| Commercial / Pricing Director | Which products can take a price rise? Who receives discounts? | Price changes and discount approval rules |
| Marketing / CRM Lead | Which customers should we retain, and which promotions pay off? | Loyalty targeting and promotion budget |
| Operations / Customer Service | What drives cancellations and returns? | Order checks and flagging high-risk orders |
| KSA retail leadership (market module) | How will a VAT or price shock change demand by sector? | Promotion timing and pricing around tax or price changes |

---

## 5. KPI tree

```
Contribution margin
├── Pocket revenue
│   ├── Gross revenue at list price       = Σ quantity × list price
│   ├── − Price leakage (below-list sales) = Σ quantity × (list price − actual price)
│   ├── − Explicit discounts               (StockCode D)
│   ├── − Cancellations & returns          (Invoice prefix C)
│   └── − Third-party fees                 (AMAZONFEE, BANK CHARGES)
└── − Cost of goods sold                   = assumed % of list revenue
```

**Revenue change bridge:** any change in revenue between two periods splits into three effects:
- **Price effect:** change in price, holding volume and mix constant
- **Volume effect:** change in total units sold
- **Mix effect:** change in the share of high- versus low-priced products and customers

**Where each leak lives in the data** *(to confirm in EDA)*

| Leak | Identified by |
|---|---|
| Price leakage | Actual unit price below the product's list price for that month |
| Explicit discounts | StockCode `D` |
| Cancellations & returns | Invoice number starting with `C`, negative quantity |
| Third-party fees | StockCodes `AMAZONFEE`, `BANK CHARGES` |
| Shipping income (not leakage, kept separate) | StockCodes `POST`, `DOT` |
| Manual adjustments (to investigate) | StockCode `M` |

---

## 6. Hypotheses

| # | Hypothesis | How we'll test it | Phase | Decision it informs |
|---|---|---|---|---|
| H1 | Price leakage is concentrated: fewer than 20% of customers account for more than 60% of below-list revenue | Compare each line's price with the product's monthly list price; Pareto of the gap by customer | 5 | Tighten discount approval for the top-leakage accounts |
| H2 | Cancellations and returns are concentrated in a small set of products and customers and can be predicted from order features | Leakage rate by product and customer; classification model scored on held-out months | 5 | Flag high-risk orders before shipping; review problem products |
| H3 | Price sensitivity differs by category, and at least one high-volume category is price-inelastic (elasticity between 0 and −1) | Log-log regression of quantity on price by category, with month controls | 5 | Targeted price increases on inelastic categories |
| H4 | Customers whose first order was heavily discounted have lower 6-month retention than those who paid near list price | Cohort retention split by first-order price realization | 5 | Limit discounts used to acquire customers; redirect to loyalty offers |
| H5 | The January 2011 UK VAT rise reduced volume more among retail-like customers than wholesale-like customers (who can reclaim VAT), with purchases pulled forward into December 2010 | Event study and difference-in-differences, wholesale-like customers as the control group | 6 | Timing of price changes and promotions around tax changes |
| H6 | The 2020 Saudi VAT rise caused a spending pull-forward in June 2020 and a larger post-rise drop in discretionary sectors than in food | Event study on SAMA weekly POS data by sector, benchmarked against the same weeks in 2019 | 6 | KSA price-shock playbook: which sectors to protect with promotions |

---

## 7. Success metrics

| KPI | Definition |
|---|---|
| Price realization | Pocket revenue ÷ gross revenue at list price |
| Leakage rate by type | Each leak ÷ gross revenue at list price |
| Recoverable margin (£) | Estimated margin regained if the recommended actions are applied |
| Cohort retention | Share of customers from a starting month who order again within 3, 6 and 12 months |
| Customer lifetime value | Expected margin from a customer over 12 months |
| Price elasticity | % change in quantity for a 1% change in price, by category |
| Return-risk model quality | Precision of the top 10% of orders flagged as high-risk |

---

## 8. Scope and assumptions

**In scope**
- Leakage diagnosis, customer segmentation, price elasticity and VAT event studies on the UK client data
- Sector-level VAT-shock analysis on Saudi macro data
- A reusable SQL engine, a pricing and promotion simulator, and an A/B test design for the top recommendation

**Out of scope**
- True product costs (not in the data)
- Inventory, logistics and supply-chain costs
- Applying Saudi findings to the UK client, or UK findings to Saudi consumers, beyond direction

**Assumptions**
- COGS is assumed at **60% of list revenue**, with sensitivity from 50% to 70%, because the data has no cost column
- List price = the most frequent unit price of a product in a given month
- Wholesale-like versus retail-like customers are inferred from order size and quantity (rule defined in EDA)
- All UK figures are in GBP; the period is December 2009 – December 2011

**Known risks to validity**
- **COVID-19:** the Saudi VAT rise came just after the 2020 lockdown ended, so its effect is mixed with reopening. This is mitigated by comparing against 2019 and across sectors.
- **Short pre-period:** the January 2010 VAT change has only one month of data before it, so H5 focuses on January 2011.
- **January seasonality:** post-Christmas demand drops every year. The wholesale-versus-retail comparison is designed to separate the VAT effect from it.
- **VAT treatment of prices:** whether listed prices include VAT is unknown and will be checked in EDA.