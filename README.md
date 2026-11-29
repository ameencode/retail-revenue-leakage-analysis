# Retail Revenue Leakage Analysis

**Where does a retailer's margin leak, and what should it do about it?** A data-led consulting case study built on a SQL-first pipeline, hypothesis testing, experiment design, and a deployed pricing simulator.

[![Live app](https://img.shields.io/badge/Live%20app-Streamlit-FF4B4B?logo=streamlit&logoColor=white)](https://retail-revenue-analysis.streamlit.app/)
![SQL](https://img.shields.io/badge/SQL-PostgreSQL%2016-336791?logo=postgresql&logoColor=white)
![SQL tests](https://img.shields.io/badge/SQL%20tests-9%20passing-2ea44f)
![Linted](https://img.shields.io/badge/linted-sqlfluff%20%7C%20ruff-blue)

**👉 [Try the simulator](https://retail-revenue-analysis.streamlit.app/)**: move the sliders to see how fixing leaks, changing prices, or different cost levels affect margin.

---

## The answer in 30 seconds

A UK online wholesaler (£19.7M of product sales, 42 countries, Dec 2009 – Dec 2011) keeps only **86.6% of its list-price revenue**.

- **The biggest leak is selling below list price: £2.2M–£2.8M** over two years, more than cancellations, fees, and bad debt combined.
- **It's concentrated:** the top 20% of customers hold ~95% of the leakage but only ~70% of revenue. **Ten accounts make up about half of it.**
- **Raising prices isn't the answer:** demand is price-elastic in every product category (−1.45 to −1.88).

**Three actions could recover an estimated £225k–£415k a year (+8–15% contribution margin):** account-level discount approval, clearance and stock discipline, and pre-shipment checks on high-risk orders. Full reasoning in the **[recommendations memo](reports/04_recommendations.md)**.

---

## The price waterfall

| Step | £ (two years) | % of list |
|---|---|---|
| List revenue | 21.34M | 100.0 |
| Price leakage (below list) | −2.78M | −13.0 |
| Price premium (above list) | +1.13M | +5.3 |
| Cancellations & returns | −0.72M | −3.4 |
| Third-party fees | −0.26M | −1.2 |
| Bad debt | −0.15M | −0.7 |
| Manual adjustments, discounts, samples | −0.09M | −0.4 |
| **Pocket revenue** | **18.47M** | **86.6** |
| Estimated cost of goods (60%, assumed) | −12.81M | −60.0 |
| **Contribution margin** | **5.67M** | **26.6** |

Every pound reconciles: a SQL test checks, month by month, that the waterfall accounts for every pound in the source data.

---

## Hypotheses tested

Each hypothesis had a decision rule written **before** the test was run.

| # | Hypothesis | Verdict | Key evidence |
|---|---|---|---|
| H1 | Price leakage is concentrated in a few customers | ✅ Supported (robust) | Top 20% hold ~95% of leakage vs ~70% of revenue; they lose 7× more per £. Holds with clearance and thin list prices excluded |
| H2 | Cancellations are concentrated and predictable | ✅ Supported | Top 20% of products hold 94.5% of cancelled value; a logistic regression on held-out months flags 10% of orders with a **lift of 2.83** |
| H3 | Some product categories are price-inelastic | ❌ Not supported | Log-log regressions with product and month fixed effects: every category elastic (−1.45 to −1.88) |
| H4 | Heavily discounted first orders lead to lower retention | ✅ Supported (after controls) | Raw data showed the *opposite*; after controlling for order size and acquisition timing, odds of retention are **28% lower** (OR 0.72, p = 0.002), stable across 4 specifications |
| H5 | The 2011 VAT rise hit retail buyers harder than wholesale | ❌ Not supported | Difference-in-differences showed no retail-specific drop; the parallel-trends assumption was violated by different seasonal calendars, reported as a design limitation |

**Experiment design:** a power analysis showed the first proposed A/B test would need ~3 years at the client's volume, so it was **redesigned** around existing accounts: 1,326 eligible accounts, a 3-month test, able to detect a 1–2 point change in price realization.

---

## How it's built

```mermaid
flowchart LR
    A[Excel source<br/>1.07M rows] -->|ingest.py| B[(raw)]
    B --> C[(staging<br/>clean, typed, deduplicated)]
    C --> D[(intermediate<br/>list prices, categories)]
    D --> E[(marts<br/>fact table, waterfall,<br/>customers, cohorts, VAT)]
    E --> F[Notebooks<br/>EDA + hypothesis tests]
    E -->|build.py| G[CSV exports]
    G --> H[Streamlit simulator]
```

**SQL does the heavy lifting.** All cleaning, modelling, and business logic lives in versioned, linted SQL files organized in layers (raw → staging → intermediate → marts). Python runs the SQL, the statistics, and the app.

### SQL highlights

| What | File | Techniques |
|---|---|---|
| Cross-sheet deduplication that keeps genuine repeated lines | [`stg_transactions.sql`](sql/staging/uk_online_retail/stg_transactions.sql) | Row hashing, `ROW_NUMBER()` copy numbering, anti-join |
| List price per product per month | [`int_list_price.sql`](sql/intermediate/int_list_price.sql) | `MODE() WITHIN GROUP`, composite primary key |
| Line-level fact table with leakage | [`fct_transaction_lines.sql`](sql/marts/fct_transaction_lines.sql) | Boolean flags, `LEFT JOIN` to preserve every line |
| Monthly price waterfall | [`mart_price_waterfall.sql`](sql/marts/mart_price_waterfall.sql) | `FILTER` aggregates, parameter CTE |
| RFM segmentation | [`dim_customer.sql`](sql/marts/dim_customer.sql) | `NTILE`, first-event-per-group |
| Cohort retention | [`mart_cohort_retention.sql`](sql/marts/mart_cohort_retention.sql) | Month arithmetic, cohort sizing |
| Product categories | [`int_product_category.sql`](sql/intermediate/int_product_category.sql) | Word-boundary regular expressions |
| VAT difference-in-differences | [`05_vat_did.sql`](sql/analysis/05_vat_did.sql) | Pivoting with `FILTER`, `UNION ALL` |
| Waterfall reconciliation test | [`assert_mart_price_waterfall_reconciles.sql`](sql/tests/assert_mart_price_waterfall_reconciles.sql) | `FULL OUTER JOIN` reconciliation |

### Data quality

- **9 SQL tests** run on every build. Each returns the rows that break a rule; zero rows means pass. The build stops before exporting if any test fails.
- **Linted:** SQL with sqlfluff (Postgres dialect), Python with ruff.
- **Reproducible:** the database was deleted and rebuilt from the raw file with two commands; all tests passed and outputs matched exactly.

---

## Run it yourself

**Prerequisites:** Docker, Python 3.11+.

```bash
git clone https://github.com/ameencode/retail-revenue-leakage-analysis.git
cd retail-revenue-leakage-analysis

python -m venv .venv
source .venv/bin/activate          # Windows (Git Bash): source .venv/Scripts/activate
pip install -r requirements-dev.txt -r app/requirements.txt

cp .env.example .env               # then set your own password
docker compose up -d               # Postgres 16 with the four schemas
```

Download **Online Retail II** from the [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii) and place `online_retail_II.xlsx` in `data/raw/`. Then:

```bash
python -m revenue_leakage.ingest   # load the raw data (~3 min)
python -m revenue_leakage.build    # build models, run tests, export marts (~1 min)
streamlit run app/streamlit_app.py # open the simulator locally
```

---

## Repository guide

```
├── sql/
│   ├── 00_init/          schema creation (runs on first database start)
│   ├── raw/              raw table definition
│   ├── staging/          cleaning and typing (one adapter per retailer)
│   ├── intermediate/     list prices, product categories
│   ├── marts/            fact table, waterfall, customers, cohorts, VAT
│   ├── tests/            9 data-quality tests
│   └── analysis/         profiling and one-off analytical queries
├── src/revenue_leakage/  ingest, build pipeline, database helpers
├── scripts/              one-off data inspection
├── notebooks/            01 EDA · 02 hypothesis tests (H1–H4) · 03 experimentation (H5, A/B design)
├── app/                  Streamlit simulator
├── data/exports/         marts exported by the pipeline (used by the app)
└── reports/              problem statement, data dictionary, design decisions, recommendations, findings log
```

**Read in this order:** [problem statement](reports/01_problem_statement.md) → [recommendations](reports/04_recommendations.md) → [design decisions](reports/03_design_decisions.md) → [notebooks](notebooks/).

---

## Limitations

- **No cost data:** contribution margin assumes cost of goods at 60% of list revenue (explore other levels in the simulator).
- **Derived list prices:** list price is each product's most common monthly price, so price leakage is given as a range.
- **22.8% of lines have no customer ID**, so customer-level findings cover ~77% of lines.
- **Observational findings** (H4) show association, not cause, which is why a randomized test is designed.
- **Data from 2009–2011:** the method transfers; the figures would be recalculated on current data.

## Coming next

- Tableau Public dashboard
- Saudi market module: applying the engine to the 2020 VAT rise (5% → 15%) using SAMA point-of-sale data

---

**Data:** Online Retail II, UCI Machine Learning Repository (Chen, 2019).