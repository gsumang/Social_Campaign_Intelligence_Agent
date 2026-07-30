import streamlit as st
import pandas as pd
from snowflake.snowpark.context import get_active_session

st.set_page_config(page_title="Lionsgate Campaign Intelligence", page_icon="🎬", layout="wide")

session = get_active_session()

DB = "SUMAN_LIONSGATE_CAMPAIGNS_DB"
SCHEMA = "CAMPAIGN_ANALYTICS"

def run_query(sql):
    return session.sql(sql).to_pandas()

# Sidebar navigation
st.sidebar.title("🎬 Lionsgate Campaign Intelligence")
page = st.sidebar.radio("Navigate", [
    "Executive Overview",
    "Spend Analysis",
    "Campaign Performance",
    "Audience Insights",
    "Recommendations"
])

# --- EXECUTIVE OVERVIEW ---
if page == "Executive Overview":
    st.title("Executive Overview")
    
    summary = run_query(f"""
        SELECT SUM(TOTAL_SPEND) as TOTAL_SPEND, SUM(TOTAL_REVENUE) as TOTAL_REVENUE,
               SUM(TOTAL_IMPRESSIONS) as TOTAL_IMPRESSIONS, SUM(TOTAL_CLICKS) as TOTAL_CLICKS,
               SUM(TOTAL_CONVERSIONS) as TOTAL_CONVERSIONS,
               ROUND(SUM(TOTAL_REVENUE)/NULLIF(SUM(TOTAL_SPEND),0),2) as OVERALL_ROAS
        FROM {DB}.{SCHEMA}.VW_CAMPAIGN_PERFORMANCE_SUMMARY
    """)
    
    col1, col2, col3, col4, col5 = st.columns(5)
    col1.metric("Total Spend", f"${summary['TOTAL_SPEND'].iloc[0]:,.0f}")
    col2.metric("Total Revenue", f"${summary['TOTAL_REVENUE'].iloc[0]:,.0f}")
    col3.metric("Overall ROAS", f"{summary['OVERALL_ROAS'].iloc[0]:.2f}x")
    col4.metric("Total Impressions", f"{summary['TOTAL_IMPRESSIONS'].iloc[0]:,.0f}")
    col5.metric("Total Conversions", f"{summary['TOTAL_CONVERSIONS'].iloc[0]:,.0f}")
    
    st.divider()
    
    col_left, col_right = st.columns(2)
    
    with col_left:
        st.subheader("Spend by Platform")
        platform_spend = run_query(f"""
            SELECT PLATFORM, SUM(TOTAL_SPEND) as SPEND
            FROM {DB}.{SCHEMA}.VW_CAMPAIGN_PERFORMANCE_SUMMARY
            GROUP BY PLATFORM ORDER BY SPEND DESC
        """)
        st.bar_chart(platform_spend.set_index("PLATFORM"))
    
    with col_right:
        st.subheader("Top Campaigns by ROAS")
        top_campaigns = run_query(f"""
            SELECT CAMPAIGN_NAME, PLATFORM, ROAS, TOTAL_SPEND
            FROM {DB}.{SCHEMA}.VW_CAMPAIGN_PERFORMANCE_SUMMARY
            WHERE ROAS IS NOT NULL
            ORDER BY ROAS DESC LIMIT 10
        """)
        st.dataframe(top_campaigns, use_container_width=True)
    
    st.subheader("Account Summary")
    account_summary = run_query(f"""
        SELECT * FROM {DB}.{SCHEMA}.VW_ACCOUNT_EXECUTIVE_SUMMARY
        ORDER BY TOTAL_SPEND DESC
    """)
    st.dataframe(account_summary, use_container_width=True)

# --- SPEND ANALYSIS ---
elif page == "Spend Analysis":
    st.title("Spend Analysis")
    
    accounts = run_query(f"SELECT DISTINCT ACCOUNT_NAME FROM {DB}.{SCHEMA}.VW_SPEND_BY_PLATFORM_DAILY ORDER BY 1")
    selected_account = st.selectbox("Select Account", ["All"] + accounts["ACCOUNT_NAME"].tolist())
    
    filter_clause = f"WHERE ACCOUNT_NAME = '{selected_account}'" if selected_account != "All" else ""
    
    st.subheader("Daily Spend by Platform")
    daily_data = run_query(f"""
        SELECT METRIC_DATE, PLATFORM, SUM(DAILY_SPEND) as SPEND
        FROM {DB}.{SCHEMA}.VW_SPEND_BY_PLATFORM_DAILY
        {filter_clause}
        GROUP BY METRIC_DATE, PLATFORM
        ORDER BY METRIC_DATE
    """)
    
    if not daily_data.empty:
        pivot_data = daily_data.pivot(index="METRIC_DATE", columns="PLATFORM", values="SPEND").fillna(0)
        st.line_chart(pivot_data)
    
    col1, col2 = st.columns(2)
    
    with col1:
        st.subheader("Platform Spend Distribution")
        platform_totals = run_query(f"""
            SELECT PLATFORM, SUM(DAILY_SPEND) as TOTAL_SPEND
            FROM {DB}.{SCHEMA}.VW_SPEND_BY_PLATFORM_DAILY
            {filter_clause}
            GROUP BY PLATFORM ORDER BY TOTAL_SPEND DESC
        """)
        st.bar_chart(platform_totals.set_index("PLATFORM"))
    
    with col2:
        st.subheader("Daily ROAS Trend")
        roas_trend = run_query(f"""
            SELECT METRIC_DATE, ROUND(SUM(DAILY_REVENUE)/NULLIF(SUM(DAILY_SPEND),0),2) as ROAS
            FROM {DB}.{SCHEMA}.VW_SPEND_BY_PLATFORM_DAILY
            {filter_clause}
            GROUP BY METRIC_DATE ORDER BY METRIC_DATE
        """)
        if not roas_trend.empty:
            st.line_chart(roas_trend.set_index("METRIC_DATE"))

# --- CAMPAIGN PERFORMANCE ---
elif page == "Campaign Performance":
    st.title("Campaign Performance")
    
    platforms = run_query(f"SELECT DISTINCT PLATFORM FROM {DB}.{SCHEMA}.VW_CAMPAIGN_PERFORMANCE_SUMMARY ORDER BY 1")
    selected_platforms = st.multiselect("Filter by Platform", platforms["PLATFORM"].tolist(), default=platforms["PLATFORM"].tolist())
    
    platform_filter = "','".join(selected_platforms)
    
    performance = run_query(f"""
        SELECT ACCOUNT_NAME, CAMPAIGN_NAME, PLATFORM, OBJECTIVE, STATUS,
               TOTAL_SPEND, TOTAL_REVENUE, ROAS, CTR_PCT, AVG_CPC, AVG_CPM,
               CONVERSION_RATE_PCT, BUDGET_UTILIZATION_PCT
        FROM {DB}.{SCHEMA}.VW_CAMPAIGN_PERFORMANCE_SUMMARY
        WHERE PLATFORM IN ('{platform_filter}')
        ORDER BY ROAS DESC NULLS LAST
    """)
    
    st.dataframe(
        performance.style.format({
            "TOTAL_SPEND": "${:,.0f}",
            "TOTAL_REVENUE": "${:,.0f}",
            "ROAS": "{:.2f}x",
            "CTR_PCT": "{:.2f}%",
            "AVG_CPC": "${:.2f}",
            "AVG_CPM": "${:.2f}",
            "CONVERSION_RATE_PCT": "{:.2f}%",
            "BUDGET_UTILIZATION_PCT": "{:.1f}%"
        }),
        use_container_width=True,
        height=600
    )

# --- AUDIENCE INSIGHTS ---
elif page == "Audience Insights":
    st.title("Audience Insights")
    
    segment_types = run_query(f"SELECT DISTINCT SEGMENT_TYPE FROM {DB}.{SCHEMA}.VW_AUDIENCE_INSIGHTS ORDER BY 1")
    selected_type = st.selectbox("Segment Type", segment_types["SEGMENT_TYPE"].tolist())
    
    st.subheader(f"Performance by {selected_type}")
    audience_data = run_query(f"""
        SELECT SEGMENT_VALUE, SUM(TOTAL_SPEND) as SPEND, SUM(TOTAL_REVENUE) as REVENUE,
               ROUND(SUM(TOTAL_REVENUE)/NULLIF(SUM(TOTAL_SPEND),0),2) as ROAS,
               ROUND(AVG(AVG_CTR)*100,2) as AVG_CTR_PCT
        FROM {DB}.{SCHEMA}.VW_AUDIENCE_INSIGHTS
        WHERE SEGMENT_TYPE = '{selected_type}'
        GROUP BY SEGMENT_VALUE
        ORDER BY ROAS DESC
    """)
    
    col1, col2 = st.columns(2)
    with col1:
        st.subheader("ROAS by Segment")
        if not audience_data.empty:
            st.bar_chart(audience_data.set_index("SEGMENT_VALUE")["ROAS"])
    
    with col2:
        st.subheader("Spend by Segment")
        if not audience_data.empty:
            st.bar_chart(audience_data.set_index("SEGMENT_VALUE")["SPEND"])
    
    st.subheader("Detailed Segment Data")
    st.dataframe(audience_data, use_container_width=True)

# --- RECOMMENDATIONS ---
elif page == "Recommendations":
    st.title("Campaign Recommendations & Budget Optimization")
    
    st.subheader("Performance Tiers")
    tier_counts = run_query(f"""
        SELECT PERFORMANCE_TIER, COUNT(*) as COUNT, 
               ROUND(AVG(ROAS),2) as AVG_ROAS,
               SUM(TOTAL_SPEND) as TOTAL_SPEND
        FROM {DB}.{SCHEMA}.VW_CAMPAIGN_RECOMMENDATIONS
        GROUP BY PERFORMANCE_TIER
        ORDER BY AVG_ROAS DESC
    """)
    st.dataframe(tier_counts, use_container_width=True)
    
    st.divider()
    
    st.subheader("🔴 Underperforming Campaigns - Action Required")
    underperformers = run_query(f"""
        SELECT ACCOUNT_NAME, CAMPAIGN_NAME, PLATFORM, ROAS, AVG_PLATFORM_ROAS,
               RECOMMENDATION, BUDGET_ADJUSTMENT_SUGGESTED
        FROM {DB}.{SCHEMA}.VW_CAMPAIGN_RECOMMENDATIONS
        WHERE PERFORMANCE_TIER IN ('UNDERPERFORMING', 'BELOW_AVERAGE')
        ORDER BY ROAS ASC
    """)
    st.dataframe(underperformers, use_container_width=True)
    
    st.divider()
    
    st.subheader("🟢 Top Performers - Scale Opportunity")
    top_performers = run_query(f"""
        SELECT ACCOUNT_NAME, CAMPAIGN_NAME, PLATFORM, ROAS, 
               RECOMMENDATION, BUDGET_ADJUSTMENT_SUGGESTED
        FROM {DB}.{SCHEMA}.VW_CAMPAIGN_RECOMMENDATIONS
        WHERE PERFORMANCE_TIER = 'TOP_PERFORMER'
        ORDER BY ROAS DESC
    """)
    st.dataframe(top_performers, use_container_width=True)
    
    st.divider()
    
    st.subheader("Budget Reallocation Summary")
    reallocation = run_query(f"""
        SELECT PLATFORM, 
               SUM(CASE WHEN BUDGET_ADJUSTMENT_SUGGESTED > 0 THEN BUDGET_ADJUSTMENT_SUGGESTED ELSE 0 END) as INCREASE_SUGGESTED,
               SUM(CASE WHEN BUDGET_ADJUSTMENT_SUGGESTED < 0 THEN BUDGET_ADJUSTMENT_SUGGESTED ELSE 0 END) as DECREASE_SUGGESTED,
               SUM(BUDGET_ADJUSTMENT_SUGGESTED) as NET_ADJUSTMENT
        FROM {DB}.{SCHEMA}.VW_CAMPAIGN_RECOMMENDATIONS
        GROUP BY PLATFORM
        ORDER BY NET_ADJUSTMENT DESC
    """)
    st.dataframe(reallocation, use_container_width=True)
