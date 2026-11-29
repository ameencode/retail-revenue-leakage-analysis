# Design Decisions

Key choices made in this project, the reasons behind them, and their trade-offs.

## Phase 3: SQL modeling

- **Why is the raw layer all TEXT?** So nothing is lost or silently converted on the way in. A bad value can't break the load. All type conversion happens in staging, where it's written in SQL and visible. If a value can't be converted, the staging build fails loudly instead of hiding the problem.

- **Why four schemas (raw → staging → intermediate → marts)?** Each layer has one job and only reads from the layer before it. If a dashboard number looks wrong, I can trace it back step by step to the original row.

- **How did I remove the duplicated rows?** The two Excel sheets overlap for 1–9 Dec 2010. I fingerprinted every row with a hash of all its columns, numbered identical rows within each sheet (1st copy, 2nd copy...), and removed a row from the older sheet only if the same copy existed in the newer one. That removed the 22,523 cross-sheet copies while keeping genuine repeated lines inside a sheet. A simple DISTINCT would have deleted real sales.

- **What does a SQL test look like here?** Each test is a query that returns the rows that break a rule, so zero rows means pass. For example: no duplicates across sheets, no missing key fields, every list price within the month's price range.

- **How do I know the waterfall is correct?** Two identities. For every normal sale, list amount − leakage + premium = actual amount, which held to the penny (£19,700,954.46). And the reconciliation test checks that, month by month, pocket revenue + shipping + excluded lines equals the staging total. Every pound is accounted for.

- **How is list price defined, and what are its limits?** The data has no list price, so I used the most frequent price of each product in each month, with ties going to the higher price. Its weakness: when a product sells only 2–3 times in a month, one sale can set the list price. I found this in EDA and test the leakage with and without those thin product-months.

- **Why a fact table first, then the waterfall?** The fact table stores every line with its list price, leakage and bucket. The waterfall just adds it up. Customer analyses reuse the same lines, so every total can be traced to individual transactions.

- **What are RFM and cohorts?** RFM scores customers 1–5 on recency, frequency and spend (using NTILE) and turns those scores into segments. Cohorts group customers by first-purchase month and track how many come back. When comparing retention, I only used cohorts old enough to be observed for 6 months, so recent customers don't drag the rates down unfairly.

## Phase 4: EDA findings that shaped the analysis

- **Why is H4 rechecked within customer-size groups?** H4 predicted that discounted first orders would lead to worse retention, but they retained better. A likely reason is that a heavily discounted first order often means a wholesale buyer on volume pricing, and wholesalers reorder by nature. That's confounding, so I recheck H4 within customer-size groups instead of trusting the raw comparison.

- **How did I investigate the August 2010 spike?** I drilled into the top leaking lines and found that a single clearance invoice explained it. Clearance and everyday discounting are different problems with different fixes, so I report them separately.

- **How did I test whether prices include VAT?** If they did, prices would jump about 2% in the two January VAT rises. I compared each product's list price with the previous month's: January looked like every other month, so prices appear to exclude VAT. The other months acted as the comparison baseline.

- **How did I define wholesale vs retail?** Order sizes had a single peak, so a cut-off line would have been arbitrary. Instead I found that anonymous invoices behave like retail (4× fewer units, higher price per unit) and used them as the retail group.

- **Implementation note:** a `%` in a SQL label broke the query, because the database driver treats `%` as a placeholder. Wrapping the SQL in SQLAlchemy's `text()` in my query helper fixed it everywhere.

- **Why did H4's answer flip after adding controls?** The raw data said discounted customers retain better. But large first orders get volume discounts *and* large buyers reorder more, and acquisition timing differed too. Comparing like with like (same first-order size, same acquisition quarter) reversed the result. I checked that the conclusion held across four ways of controlling for size before accepting it.

- **Why is H5 reported as not supported rather than as a weak effect?** Difference-in-differences only works if both groups would have moved in parallel without the VAT change. Plotting the weekly series before reading the numbers showed they didn't: retail and wholesale follow different seasonal calendars. Rather than claim an effect the design can't support, I reported the limitation and what a clean test would need (a comparison year without a VAT change).

- **Why was the first A/B test design replaced?** The power calculation showed that testing the acquisition-discount cap would need about 3 years at the client's rate of new customers. Rather than recommend a test that could never finish, I redesigned it around the bigger lever (existing accounts' discounts), where the pool already exists and the metric responds within weeks. That brought the test from about 35 months down to 3.

- **How do I know the project is reproducible?** I deleted the database and rebuilt everything from the raw Excel file with two commands. All 9 SQL tests passed and the exported marts matched the originals exactly.