"""Revenue leakage simulator: explore how fixing leaks and changing prices affects margin."""

from pathlib import Path

import pandas as pd
import plotly.express as px
import plotly.graph_objects as go
import streamlit as st

DATA_DIR = Path(__file__).resolve().parents[1] / "data" / "exports"

# The data covers 1 Dec 2009 to 9 Dec 2011 (738 days); figures are converted to annual values
PERIOD_DAYS = 738
ANNUAL = 365 / PERIOD_DAYS

OTHER_LEAKS = ["product_other", "discounts", "fees", "bad_debt", "manual_adjustments", "samples"]

st.set_page_config(page_title="Retail Revenue Leakage Simulator", layout="wide")


# ---------- Data ----------
@st.cache_data
def load_data():
    waterfall = pd.read_csv(DATA_DIR / "mart_price_waterfall.csv")
    customers = pd.read_csv(DATA_DIR / "dim_customer.csv")
    return waterfall, customers


waterfall, customers = load_data()
totals = waterfall.sum(numeric_only=True)

# Annual baseline, from the SQL price waterfall
list_revenue = totals["list_revenue"] * ANNUAL
price_leakage = totals["price_leakage"] * ANNUAL
price_premium = totals["price_premium"] * ANNUAL
cancellations = totals["cancellations"] * ANNUAL
other_leaks = totals[OTHER_LEAKS].sum() * ANNUAL
pocket_today = list_revenue + price_leakage + price_premium + cancellations + other_leaks


# ---------- Helpers ----------
def money(value):
    """Format as £ millions, with a proper minus sign for losses."""
    sign = "−" if value < 0 else ""
    return f"{sign}£{abs(value) / 1e6:.2f}M"


def scenario(leak_recovered=0.0, cancels_prevented=0.0, price_change=0.0,
             elasticity=-1.6, cogs_rate=0.60):
    """Annual pocket revenue and contribution margin for one scenario."""
    volume = (1 + price_change) ** elasticity        # units sold, relative to today
    revenue_factor = (1 + price_change) * volume     # revenue, relative to today
    pocket = (
        list_revenue * revenue_factor
        + price_leakage * revenue_factor * (1 - leak_recovered)
        + price_premium * revenue_factor
        + cancellations * revenue_factor * (1 - cancels_prevented)
        + other_leaks * revenue_factor
    )
    cogs = cogs_rate * list_revenue * volume         # costs follow units, not price
    return {"pocket": pocket, "margin": pocket - cogs, "volume_change": volume - 1}


# ---------- Page header ----------
st.title("Retail Revenue Leakage Simulator")
st.caption(
    "UK online wholesaler, Dec 2009 – Dec 2011. All figures are annual. "
    "Built on a tested SQL pipeline: see the GitHub repo for the full analysis."
)

# ---------- Sidebar: scenario controls ----------
st.sidebar.header("Scenario")
leak_recovered = st.sidebar.slider("Price leakage recovered (%)", 0, 50, 20) / 100
cancels_prevented = st.sidebar.slider("Cancellations prevented (%)", 0, 50, 10) / 100
price_change = st.sidebar.slider("List price change (%)", -10, 10, 0) / 100
elasticity = st.sidebar.slider("Price elasticity", -2.5, -0.5, -1.6, 0.05)
cogs_rate = st.sidebar.slider("Cost of goods (% of list price)", 30, 80, 60) / 100

base = scenario(cogs_rate=cogs_rate)
new = scenario(leak_recovered, cancels_prevented, price_change, elasticity, cogs_rate)

# ---------- Headline metrics ----------
col1, col2, col3 = st.columns(3)
col1.metric(
    "Pocket revenue",
    money(new["pocket"]),
    f"£{(new['pocket'] - base['pocket']) / 1e3:+,.0f}k vs today",
)
col2.metric(
    "Contribution margin",
    money(new["margin"]),
    f"{(new['margin'] / base['margin'] - 1):+.1%} vs today",
)
col3.metric("Units sold", f"{new['volume_change']:+.1%}", "vs today", delta_color="off")

# ---------- Today's waterfall ----------
st.subheader("Where the revenue goes today (axis starts at £8M)")
labels = ["List revenue", "Price leakage", "Price premium", "Cancellations",
          "Other leaks", "Pocket revenue"]
values = [list_revenue, price_leakage, price_premium, cancellations, other_leaks, pocket_today]

fig = go.Figure(go.Waterfall(
    x=labels,
    y=values,
    measure=["absolute", "relative", "relative", "relative", "relative", "total"],
    text=[money(v) for v in values],
    textposition="outside",
))
fig.update_layout(yaxis_title="£ per year", showlegend=False)
fig.update_yaxes(range=[8e6, 11e6])
st.plotly_chart(fig, use_container_width=True)

# ---------- Customer segments ----------
st.subheader("Revenue by customer segment")
segments = (
    customers.groupby("rfm_segment", as_index=False)
    .agg(customers=("customer_id", "count"), net_revenue=("net_revenue", "sum"))
    .sort_values("net_revenue", ascending=False)
)
st.plotly_chart(
    px.bar(segments, x="rfm_segment", y="net_revenue", hover_data=["customers"]),
    use_container_width=True,
)

# ---------- Assumptions ----------
with st.expander("How the simulator works"):
    st.markdown("""
- **Price leakage recovered:** share of below-list discounting removed. Assumes no loss of volume;
  the proposed A/B test measures this directly with order-frequency guardrails.
- **List price change and elasticity:** units sold change by (1 + price change) ^ elasticity.
  The analysis found elasticities of −1.45 to −1.88 across product categories (default −1.6).
- **Cost of goods:** not in the source data; 60% is an assumption. Costs follow units sold,
  so a price rise can raise margin even when revenue falls.
- **Annual figures:** two-year totals × 365 / 738 days.
""")