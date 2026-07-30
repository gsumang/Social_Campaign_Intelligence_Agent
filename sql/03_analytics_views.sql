-- =============================================================================
-- Lionsgate Social Campaign Intelligence - Analytics Views
-- =============================================================================

USE ROLE "SNOWFLAKE-ILABS-EMERGEPR";
USE WAREHOUSE EMERGEPR_WH_M;
USE DATABASE SUMAN_LIONSGATE_CAMPAIGNS_DB;
USE SCHEMA CAMPAIGN_ANALYTICS;

-- =============================================================================
-- VW_CAMPAIGN_PERFORMANCE_SUMMARY
-- Aggregated KPIs by campaign and platform
-- =============================================================================
CREATE OR REPLACE VIEW VW_CAMPAIGN_PERFORMANCE_SUMMARY AS
SELECT 
    a.ACCOUNT_NAME,
    c.CAMPAIGN_NAME,
    c.PLATFORM,
    c.OBJECTIVE,
    c.STATUS,
    c.START_DATE,
    c.END_DATE,
    c.TOTAL_BUDGET,
    SUM(m.SPEND) AS TOTAL_SPEND,
    SUM(m.IMPRESSIONS) AS TOTAL_IMPRESSIONS,
    SUM(m.CLICKS) AS TOTAL_CLICKS,
    SUM(m.CONVERSIONS) AS TOTAL_CONVERSIONS,
    SUM(m.REVENUE) AS TOTAL_REVENUE,
    SUM(m.VIDEO_VIEWS) AS TOTAL_VIDEO_VIEWS,
    ROUND(SUM(m.REVENUE) / NULLIF(SUM(m.SPEND), 0), 2) AS ROAS,
    ROUND(SUM(m.CLICKS) / NULLIF(SUM(m.IMPRESSIONS), 0) * 100, 2) AS CTR_PCT,
    ROUND(SUM(m.SPEND) / NULLIF(SUM(m.CLICKS), 0), 2) AS AVG_CPC,
    ROUND(SUM(m.SPEND) * 1000 / NULLIF(SUM(m.IMPRESSIONS), 0), 2) AS AVG_CPM,
    ROUND(SUM(m.CONVERSIONS) / NULLIF(SUM(m.CLICKS), 0) * 100, 2) AS CONVERSION_RATE_PCT,
    ROUND(SUM(m.SPEND) / NULLIF(c.TOTAL_BUDGET, 0) * 100, 1) AS BUDGET_UTILIZATION_PCT
FROM CAMPAIGNS c
JOIN ACCOUNTS a ON c.ACCOUNT_ID = a.ACCOUNT_ID
LEFT JOIN CAMPAIGN_DAILY_METRICS m ON c.CAMPAIGN_ID = m.CAMPAIGN_ID
GROUP BY a.ACCOUNT_NAME, c.CAMPAIGN_NAME, c.PLATFORM, c.OBJECTIVE, c.STATUS, c.START_DATE, c.END_DATE, c.TOTAL_BUDGET;

-- =============================================================================
-- VW_SPEND_BY_PLATFORM_DAILY
-- Daily spend trends by platform with cumulative tracking
-- =============================================================================
CREATE OR REPLACE VIEW VW_SPEND_BY_PLATFORM_DAILY AS
SELECT 
    m.METRIC_DATE,
    c.PLATFORM,
    a.ACCOUNT_NAME,
    SUM(m.SPEND) AS DAILY_SPEND,
    SUM(m.IMPRESSIONS) AS DAILY_IMPRESSIONS,
    SUM(m.CLICKS) AS DAILY_CLICKS,
    SUM(m.CONVERSIONS) AS DAILY_CONVERSIONS,
    SUM(m.REVENUE) AS DAILY_REVENUE,
    ROUND(SUM(m.REVENUE) / NULLIF(SUM(m.SPEND), 0), 2) AS DAILY_ROAS,
    SUM(SUM(m.SPEND)) OVER (PARTITION BY c.PLATFORM, a.ACCOUNT_NAME ORDER BY m.METRIC_DATE) AS CUMULATIVE_SPEND
FROM CAMPAIGN_DAILY_METRICS m
JOIN CAMPAIGNS c ON m.CAMPAIGN_ID = c.CAMPAIGN_ID
JOIN ACCOUNTS a ON c.ACCOUNT_ID = a.ACCOUNT_ID
GROUP BY m.METRIC_DATE, c.PLATFORM, a.ACCOUNT_NAME;

-- =============================================================================
-- VW_AUDIENCE_INSIGHTS
-- Best/worst performing audience segments with ranking
-- =============================================================================
CREATE OR REPLACE VIEW VW_AUDIENCE_INSIGHTS AS
SELECT 
    a.ACCOUNT_NAME,
    c.PLATFORM,
    seg.SEGMENT_TYPE,
    seg.SEGMENT_VALUE,
    SUM(seg.IMPRESSIONS) AS TOTAL_IMPRESSIONS,
    SUM(seg.CLICKS) AS TOTAL_CLICKS,
    SUM(seg.CONVERSIONS) AS TOTAL_CONVERSIONS,
    SUM(seg.SPEND) AS TOTAL_SPEND,
    SUM(seg.REVENUE) AS TOTAL_REVENUE,
    ROUND(AVG(seg.CTR), 6) AS AVG_CTR,
    ROUND(AVG(seg.CONVERSION_RATE), 6) AS AVG_CONVERSION_RATE,
    ROUND(SUM(seg.REVENUE) / NULLIF(SUM(seg.SPEND), 0), 2) AS SEGMENT_ROAS,
    RANK() OVER (PARTITION BY a.ACCOUNT_NAME, seg.SEGMENT_TYPE ORDER BY SUM(seg.REVENUE) / NULLIF(SUM(seg.SPEND), 0) DESC) AS ROAS_RANK
FROM AUDIENCE_SEGMENTS seg
JOIN CAMPAIGNS c ON seg.CAMPAIGN_ID = c.CAMPAIGN_ID
JOIN ACCOUNTS a ON c.ACCOUNT_ID = a.ACCOUNT_ID
GROUP BY a.ACCOUNT_NAME, c.PLATFORM, seg.SEGMENT_TYPE, seg.SEGMENT_VALUE;

-- =============================================================================
-- VW_CAMPAIGN_RECOMMENDATIONS
-- Performance tiers with budget reallocation recommendations
-- =============================================================================
CREATE OR REPLACE VIEW VW_CAMPAIGN_RECOMMENDATIONS AS
WITH campaign_stats AS (
    SELECT 
        a.ACCOUNT_NAME,
        c.CAMPAIGN_ID,
        c.CAMPAIGN_NAME,
        c.PLATFORM,
        c.OBJECTIVE,
        c.TOTAL_BUDGET,
        SUM(m.SPEND) AS TOTAL_SPEND,
        SUM(m.REVENUE) AS TOTAL_REVENUE,
        ROUND(SUM(m.REVENUE) / NULLIF(SUM(m.SPEND), 0), 2) AS ROAS,
        ROUND(SUM(m.CLICKS) / NULLIF(SUM(m.IMPRESSIONS), 0) * 100, 2) AS CTR_PCT,
        ROUND(SUM(m.CONVERSIONS) / NULLIF(SUM(m.CLICKS), 0) * 100, 2) AS CONV_RATE_PCT
    FROM CAMPAIGNS c
    JOIN ACCOUNTS a ON c.ACCOUNT_ID = a.ACCOUNT_ID
    LEFT JOIN CAMPAIGN_DAILY_METRICS m ON c.CAMPAIGN_ID = m.CAMPAIGN_ID
    GROUP BY a.ACCOUNT_NAME, c.CAMPAIGN_ID, c.CAMPAIGN_NAME, c.PLATFORM, c.OBJECTIVE, c.TOTAL_BUDGET
),
benchmarks AS (
    SELECT 
        PLATFORM,
        AVG(ROAS) AS AVG_PLATFORM_ROAS,
        AVG(CTR_PCT) AS AVG_PLATFORM_CTR,
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY ROAS) AS ROAS_P25
    FROM campaign_stats
    GROUP BY PLATFORM
)
SELECT 
    cs.ACCOUNT_NAME,
    cs.CAMPAIGN_NAME,
    cs.PLATFORM,
    cs.OBJECTIVE,
    cs.TOTAL_SPEND,
    cs.TOTAL_REVENUE,
    cs.ROAS,
    cs.CTR_PCT,
    cs.CONV_RATE_PCT,
    b.AVG_PLATFORM_ROAS,
    CASE 
        WHEN cs.ROAS < b.ROAS_P25 THEN 'UNDERPERFORMING'
        WHEN cs.ROAS >= b.AVG_PLATFORM_ROAS * 1.5 THEN 'TOP_PERFORMER'
        WHEN cs.ROAS >= b.AVG_PLATFORM_ROAS THEN 'AVERAGE'
        ELSE 'BELOW_AVERAGE'
    END AS PERFORMANCE_TIER,
    CASE 
        WHEN cs.ROAS < b.ROAS_P25 THEN 'REDUCE budget by 30%, reallocate to top performers on same account'
        WHEN cs.ROAS >= b.AVG_PLATFORM_ROAS * 1.5 THEN 'INCREASE budget by 25%, scale winning creative'
        WHEN cs.ROAS < b.AVG_PLATFORM_ROAS THEN 'OPTIMIZE targeting and creative, test new audiences'
        ELSE 'MAINTAIN current strategy, test incremental improvements'
    END AS RECOMMENDATION,
    CASE 
        WHEN cs.ROAS < b.ROAS_P25 THEN ROUND(cs.TOTAL_BUDGET * -0.30, 0)
        WHEN cs.ROAS >= b.AVG_PLATFORM_ROAS * 1.5 THEN ROUND(cs.TOTAL_BUDGET * 0.25, 0)
        ELSE 0
    END AS BUDGET_ADJUSTMENT_SUGGESTED
FROM campaign_stats cs
JOIN benchmarks b ON cs.PLATFORM = b.PLATFORM;

-- =============================================================================
-- VW_CAMPAIGN_FACTS (Denormalized)
-- Pre-joined fact table for Semantic View (avoids relationship issues)
-- =============================================================================
CREATE OR REPLACE VIEW VW_CAMPAIGN_FACTS AS
SELECT
    a.ACCOUNT_ID,
    a.ACCOUNT_NAME,
    a.TITLE_TYPE,
    a.GENRE,
    a.RELEASE_DATE,
    a.TOTAL_MARKETING_BUDGET,
    c.CAMPAIGN_ID,
    c.CAMPAIGN_NAME,
    c.PLATFORM,
    c.OBJECTIVE,
    c.STATUS AS CAMPAIGN_STATUS,
    c.START_DATE,
    c.END_DATE,
    c.TOTAL_BUDGET,
    c.DAILY_BUDGET,
    c.TARGET_AUDIENCE,
    c.BID_STRATEGY,
    m.METRIC_DATE,
    m.SPEND,
    m.IMPRESSIONS,
    m.CLICKS,
    m.CONVERSIONS,
    m.REVENUE,
    m.VIDEO_VIEWS,
    m.VIDEO_COMPLETIONS,
    m.ENGAGEMENTS,
    m.SHARES,
    m.COMMENTS,
    m.SAVES,
    m.REACH,
    m.CPM,
    m.CPC,
    m.CTR,
    m.ROAS
FROM CAMPAIGN_DAILY_METRICS m
JOIN CAMPAIGNS c ON m.CAMPAIGN_ID = c.CAMPAIGN_ID
JOIN ACCOUNTS a ON c.ACCOUNT_ID = a.ACCOUNT_ID;

-- =============================================================================
-- VW_AUDIENCE_FACTS (Denormalized)
-- Pre-joined audience data for Semantic View
-- =============================================================================
CREATE OR REPLACE VIEW VW_AUDIENCE_FACTS AS
SELECT
    a.ACCOUNT_NAME,
    c.CAMPAIGN_NAME,
    c.PLATFORM,
    c.OBJECTIVE,
    seg.SEGMENT_TYPE,
    seg.SEGMENT_VALUE,
    seg.IMPRESSIONS,
    seg.CLICKS,
    seg.CONVERSIONS,
    seg.SPEND,
    seg.REVENUE,
    seg.CTR,
    seg.CONVERSION_RATE,
    seg.ROAS
FROM AUDIENCE_SEGMENTS seg
JOIN CAMPAIGNS c ON seg.CAMPAIGN_ID = c.CAMPAIGN_ID
JOIN ACCOUNTS a ON c.ACCOUNT_ID = a.ACCOUNT_ID;

-- =============================================================================
-- VW_ACCOUNT_EXECUTIVE_SUMMARY
-- Per-account summary for executive reporting
-- =============================================================================
CREATE OR REPLACE VIEW VW_ACCOUNT_EXECUTIVE_SUMMARY AS
SELECT 
    a.ACCOUNT_NAME,
    a.TITLE_TYPE,
    a.GENRE,
    a.RELEASE_DATE,
    a.TOTAL_MARKETING_BUDGET,
    COUNT(DISTINCT c.CAMPAIGN_ID) AS TOTAL_CAMPAIGNS,
    COUNT(DISTINCT c.PLATFORM) AS PLATFORMS_USED,
    SUM(m.SPEND) AS TOTAL_SPEND,
    SUM(m.REVENUE) AS TOTAL_REVENUE,
    ROUND(SUM(m.REVENUE) / NULLIF(SUM(m.SPEND), 0), 2) AS OVERALL_ROAS,
    SUM(m.IMPRESSIONS) AS TOTAL_IMPRESSIONS,
    SUM(m.CLICKS) AS TOTAL_CLICKS,
    SUM(m.CONVERSIONS) AS TOTAL_CONVERSIONS,
    ROUND(SUM(m.SPEND) / NULLIF(a.TOTAL_MARKETING_BUDGET, 0) * 100, 1) AS BUDGET_SPENT_PCT,
    ROUND(SUM(m.CLICKS) / NULLIF(SUM(m.IMPRESSIONS), 0) * 100, 2) AS OVERALL_CTR_PCT,
    MAX(m.METRIC_DATE) AS LAST_ACTIVITY_DATE
FROM ACCOUNTS a
LEFT JOIN CAMPAIGNS c ON a.ACCOUNT_ID = c.ACCOUNT_ID
LEFT JOIN CAMPAIGN_DAILY_METRICS m ON c.CAMPAIGN_ID = m.CAMPAIGN_ID
GROUP BY a.ACCOUNT_NAME, a.TITLE_TYPE, a.GENRE, a.RELEASE_DATE, a.TOTAL_MARKETING_BUDGET;
