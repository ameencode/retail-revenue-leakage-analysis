# Recommendations: Recovering Margin from Revenue Leakage

**Departments:** CFO, Commercial Director, Marketing Lead, Head of Operations
**Date:** November 2026
**Data:** UK online wholesale retailer, Dec 2009 – Dec 2011 (1.04M transaction lines, 42 countries)

---

## Executive summary

The client keeps **86.6% of its list-price revenue**: £18.47M of £21.34M over two years. The largest leak is **selling below list price (£2.2M–£2.8M)**, followed by cancellations (£0.72M) and third-party fees (£0.26M).

The leakage is highly concentrated. **Ten accounts account for about half of all price leakage**, and a single account for 13%. Everyday pricing is disciplined: 93% of sales lines sell at or above list price.

**Three actions could recover an estimated £225k–£415k a year, raising contribution margin by 8–15%:**

1. **Put discounts beyond the published volume tiers under manager approval**, starting with the accounts that drive most of the leakage (£105k–£210k a year).
2. **Reduce clearance losses** through tighter stock buying and a floor price on clearance sales (£100k–£170k a year).
3. **Check the highest-risk 10% of orders before shipping**, and confirm very large orders before they are booked (£20k–£35k a year).

**One thing not to do:** raise list prices across the board. Demand is price-elastic in every product category, so revenue would fall.

Action 1 can be proven with a **3-month randomized test** on 1,326 existing accounts before full rollout.

---

## What was found

| Finding | Evidence |
|---|---|
| Price leakage is the largest leak | £2.2M–£2.8M below list price (13% of list revenue), against £0.72M cancellations and £0.26M fees |
| It is concentrated in a few accounts | The top 20% of customers hold ~95% of leakage but only ~70% of list revenue, losing 7× more per £ than other customers |
| Half of it is deep cuts | Lines sold below half of list are 1.4% of lines but £1.37M of leakage: mainly clearance orders |
| Retail buyers pay list price | Anonymous (retail-like) orders account for only ~£20k of leakage; nearly all of it is in registered wholesale accounts |
| Deep acquisition discounts don't buy loyalty | After controlling for order size and timing, customers whose first order was heavily discounted have 28% lower odds of ordering again within 6 months |
| Cancellations are predictable | A simple model flags 10% of orders that are cancelled 64% of the time (against 23% on average), catching 28% of all cancelled orders |
| List-price rises are not a revenue lever | Every product category is price-elastic (−1.45 to −1.88): a 10% rise loses 15–17% of volume |

---

## Recommendations

### 1. Put discounts beyond the volume tiers under approval
**Owner:** Commercial Director | **Impact:** £105k–£210k a year | **Timing:** test now, roll out in Q2

- Discounts beyond the published volume tiers need manager approval, enforced in the ordering system rather than left to memory.
- Start with the **three regular accounts on deep discounts** (34–38% below list on 82–145 orders each), which account for about £521k of leakage over two years. Review their terms individually.
- Volume-tier accounts (12–16% below list) keep their tiers, but check that the tiers are earning enough extra volume to justify them.
- Apply the same principle to new accounts: cap first-order discounts and reward the second order instead, since deep acquisition discounts are linked to lower retention.
- **Risk:** accounts may buy less or move to competitors. **Mitigation:** the randomized test below monitors order frequency and units as guardrails.

### 2. Reduce clearance losses
**Owner:** Head of Operations / Buying | **Impact:** £100k–£170k a year | **Timing:** next buying cycle

- Clearance orders sell thousands of units at 2–10% of list price. One customer's clearance orders cost about £225k in leakage; a single invoice in August 2010 accounted for at least £186k.
- Identify slow-moving lines earlier and buy less of them, so less stock needs clearing.
- Set a **floor price** for clearance sales and approve any clearance order above a set value.
- **Risk:** holding unsold stock for longer. **Mitigation:** compare the clearance price with storage and write-off costs before setting the floor.

### 3. Check high-risk orders before shipping
**Owner:** Head of Operations | **Impact:** £20k–£35k a year | **Timing:** within a month

- Score each order with the cancellation model. Its strongest signals are the customer's past cancellations and the order's size.
- Contact the customer to confirm the highest-risk 10% of orders before they ship.
- Confirm very large orders before booking them. Two order-entry errors were reversed for about £246k, inflating both sales and cancellation figures.
- **Risk:** delaying good orders. **Mitigation:** a same-day check, applied only to the flagged 10%.

---

## What not to do

**Don't raise list prices across the board.** Demand is elastic in every category, so a 10% rise would reduce revenue. A price rise could still increase profit if the cost of goods is above about 39% of price, but the true cost level isn't in the data. The pricing simulator lets the client explore this with their own cost figures.

---

## How to prove Action 1 before rolling it out

| Element | Design |
|---|---|
| Who | All 1,326 active accounts paying more than 5% below list, split 50/50 at random |
| Treatment | Discounts beyond volume tiers need approval, enforced in the ordering system |
| Primary measure | Price realization (actual ÷ list) over 3 months |
| Guardrails | Order frequency and units: stop if either falls more than 10% |
| Sensitivity | Detects an improvement as small as about 1–2 points of realization |
| Duration | 3 months, starting immediately |

A test of the acquisition-discount cap was also designed, but at about 37 eligible new customers a month it would need nearly three years, so that change should be introduced as a monitored policy with a holdout group instead.

---

## Applying this in Saudi Arabia

The leakage engine is built so that any retailer whose transactions can be mapped to the standard data schema can run the same pipeline. Three lessons carry over to the Saudi market, where VAT rose from 5% to 15% in July 2020:

- **Separate wholesale and retail buyers when reading a tax change.** Business buyers reclaim VAT and are largely unaffected; retail buyers bear the full increase.
- **Compare against the seasonal calendar before blaming tax.** In this analysis, differences in seasonal buying patterns completely masked any VAT effect. In Saudi Arabia, Ramadan and Eid move through the Gregorian calendar each year, which makes this check even more important.
- **Discount governance is universal.** Concentrated, untracked discounts to a few accounts are a common leak in any market and can be measured the same way.

---

## Limitations

- **No cost data:** contribution margin assumes cost of goods at 60% of list revenue.
- **Derived list prices:** list price is each product's most common monthly price. Where a product sold only a few times in a month, this is less reliable, which is why price leakage is given as a range.
- **Missing customer IDs:** 22.8% of lines have no customer ID, so customer-level findings cover about 77% of lines.
- **Associations, not proof:** the acquisition-discount finding is observational, which is why a randomized test is recommended before acting on Action 1.
- **Age of the data:** the data covers 2009–2011, so the method transfers but the figures should be recalculated on current data.

---

## Next steps

1. **This month:** start the 3-month discount-approval test, and review the terms of the three deep-discount accounts.
2. **Next buying cycle:** introduce the clearance floor price and the slow-mover review.
3. **Within a month:** start pre-shipment checks on the highest-risk 10% of orders.
4. **Ongoing:** rerun the pipeline monthly to track price realization and leakage by account.