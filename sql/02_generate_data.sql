-- =============================================================================
-- Lionsgate Social Campaign Intelligence - Synthetic Data Generation
-- Generates 6 months of realistic campaign data for 6 Lionsgate titles
-- Platforms: Meta, Snapchat, Reddit, TikTok, X (Twitter)
-- =============================================================================

USE ROLE "SNOWFLAKE-ILABS-EMERGEPR";
USE WAREHOUSE EMERGEPR_WH_M;
USE DATABASE SUMAN_LIONSGATE_CAMPAIGNS_DB;
USE SCHEMA CAMPAIGN_ANALYTICS;

-- =============================================================================
-- INSERT ACCOUNTS (6 Lionsgate titles)
-- =============================================================================
INSERT INTO ACCOUNTS 
(ACCOUNT_NAME, TITLE_TYPE, GENRE, RELEASE_DATE, TOTAL_MARKETING_BUDGET, REGION)
VALUES
('John Wick 5', 'MOVIE', 'Action/Thriller', '2026-03-21', 45000000, 'GLOBAL'),
('The Hunger Games: Sunrise on the Reaping', 'MOVIE', 'Sci-Fi/Action', '2026-11-20', 60000000, 'GLOBAL'),
('Saw XI', 'MOVIE', 'Horror/Thriller', '2026-10-25', 25000000, 'NORTH_AMERICA'),
('Ballerina', 'MOVIE', 'Action/Thriller', '2026-06-06', 35000000, 'GLOBAL'),
('The Continental Season 2', 'SERIES', 'Action/Drama', '2026-09-15', 20000000, 'NORTH_AMERICA'),
('Now You See Me 3', 'MOVIE', 'Thriller/Mystery', '2026-11-14', 40000000, 'GLOBAL');

-- =============================================================================
-- INSERT CAMPAIGNS (29 campaigns across 5 platforms)
-- =============================================================================
INSERT INTO CAMPAIGNS
(ACCOUNT_ID, CAMPAIGN_NAME, PLATFORM, OBJECTIVE, START_DATE, END_DATE, DAILY_BUDGET, TOTAL_BUDGET, STATUS, TARGET_AUDIENCE, BID_STRATEGY)
SELECT * FROM VALUES
-- John Wick 5 (Account 1)
(1, 'JW5 - Meta Awareness Blitz', 'META', 'AWARENESS', '2026-01-15', '2026-03-21', 15000, 975000, 'COMPLETED', 'Action fans 18-44', 'LOWEST_COST'),
(1, 'JW5 - Meta Conversion Push', 'META', 'CONVERSIONS', '2026-02-15', '2026-03-21', 20000, 700000, 'COMPLETED', 'Moviegoers 25-54', 'COST_CAP'),
(1, 'JW5 - TikTok Viral Campaign', 'TIKTOK', 'VIDEO_VIEWS', '2026-01-20', '2026-03-21', 12000, 720000, 'COMPLETED', 'Gen Z Action Fans', 'MAXIMUM_DELIVERY'),
(1, 'JW5 - X Engagement Drive', 'X', 'CONSIDERATION', '2026-02-01', '2026-03-21', 8000, 392000, 'COMPLETED', 'Action Movie Enthusiasts', 'AUTO_BID'),
(1, 'JW5 - Snapchat AR Lens', 'SNAPCHAT', 'AWARENESS', '2026-02-10', '2026-03-21', 10000, 400000, 'COMPLETED', '13-34 Entertainment', 'AUTO_BID'),
(1, 'JW5 - Reddit Community Buzz', 'REDDIT', 'CONSIDERATION', '2026-01-25', '2026-03-21', 5000, 280000, 'COMPLETED', 'r/movies r/JohnWick r/action', 'CPC'),
-- Hunger Games (Account 2)
(2, 'HG - Meta Teaser Awareness', 'META', 'AWARENESS', '2026-05-01', '2026-07-29', 18000, 1620000, 'ACTIVE', 'YA Fans 16-35', 'LOWEST_COST'),
(2, 'HG - TikTok Challenge Launch', 'TIKTOK', 'VIDEO_VIEWS', '2026-05-15', '2026-07-29', 15000, 1125000, 'ACTIVE', 'Gen Z Book Lovers', 'MAXIMUM_DELIVERY'),
(2, 'HG - Snapchat Story Takeover', 'SNAPCHAT', 'AWARENESS', '2026-06-01', '2026-07-29', 12000, 708000, 'ACTIVE', '13-28 Sci-Fi Fans', 'TARGET_COST'),
(2, 'HG - Reddit AMA + Promoted', 'REDDIT', 'CONSIDERATION', '2026-05-20', '2026-07-29', 6000, 420000, 'ACTIVE', 'r/HungerGames r/YAlit', 'CPC'),
(2, 'HG - X Countdown Campaign', 'X', 'AWARENESS', '2026-06-15', '2026-07-29', 9000, 405000, 'ACTIVE', 'Sci-Fi Movie Fans', 'AUTO_BID'),
-- Saw XI (Account 3)
(3, 'SAW XI - Meta Horror Fans', 'META', 'CONVERSIONS', '2026-08-01', '2026-10-25', 10000, 860000, 'ACTIVE', 'Horror Fans 18-44', 'COST_CAP'),
(3, 'SAW XI - TikTok Scare Clips', 'TIKTOK', 'VIDEO_VIEWS', '2026-08-15', '2026-10-25', 8000, 568000, 'ACTIVE', 'Horror Community 18-34', 'MAXIMUM_DELIVERY'),
(3, 'SAW XI - Reddit Horror Community', 'REDDIT', 'CONSIDERATION', '2026-08-10', '2026-10-25', 4000, 304000, 'ACTIVE', 'r/horror r/saw r/movies', 'CPC'),
(3, 'SAW XI - X Teaser Drops', 'X', 'AWARENESS', '2026-09-01', '2026-10-25', 6000, 330000, 'ACTIVE', 'Horror Enthusiasts', 'AUTO_BID'),
-- Ballerina (Account 4)
(4, 'Ballerina - Meta Action Women', 'META', 'AWARENESS', '2026-03-15', '2026-06-06', 14000, 1176000, 'COMPLETED', 'Women 18-44 Action Fans', 'LOWEST_COST'),
(4, 'Ballerina - TikTok Dance Challenge', 'TIKTOK', 'VIDEO_VIEWS', '2026-04-01', '2026-06-06', 11000, 726000, 'COMPLETED', 'Dance Community 16-30', 'MAXIMUM_DELIVERY'),
(4, 'Ballerina - Snapchat Filters', 'SNAPCHAT', 'AWARENESS', '2026-04-15', '2026-06-06', 9000, 468000, 'COMPLETED', '13-30 Female Entertainment', 'AUTO_BID'),
(4, 'Ballerina - X Premiere Promo', 'X', 'CONVERSIONS', '2026-05-01', '2026-06-06', 7000, 252000, 'COMPLETED', 'Action Movie Fans', 'TARGET_COST'),
(4, 'Ballerina - Reddit Female Action', 'REDDIT', 'CONSIDERATION', '2026-04-10', '2026-06-06', 4500, 256500, 'COMPLETED', 'r/movies r/ActionHeroines', 'CPC'),
-- The Continental S2 (Account 5)
(5, 'Continental S2 - Meta Retargeting', 'META', 'CONVERSIONS', '2026-07-01', '2026-09-15', 8000, 616000, 'ACTIVE', 'JW Universe Fans 25-54', 'COST_CAP'),
(5, 'Continental S2 - TikTok BTS', 'TIKTOK', 'VIDEO_VIEWS', '2026-07-15', '2026-09-15', 7000, 434000, 'ACTIVE', 'Series Fans 18-40', 'MAXIMUM_DELIVERY'),
(5, 'Continental S2 - X Series Hype', 'X', 'CONSIDERATION', '2026-07-20', '2026-09-15', 5000, 285000, 'ACTIVE', 'TV Series Enthusiasts', 'AUTO_BID'),
(5, 'Continental S2 - Reddit Fan Engage', 'REDDIT', 'CONSIDERATION', '2026-08-01', '2026-09-15', 3500, 157500, 'ACTIVE', 'r/TheContinental r/JohnWick', 'CPC'),
-- Now You See Me 3 (Account 6)
(6, 'NYSM3 - Meta Mystery Teasers', 'META', 'AWARENESS', '2026-06-01', '2026-07-29', 16000, 944000, 'ACTIVE', 'Thriller Fans 18-45', 'LOWEST_COST'),
(6, 'NYSM3 - TikTok Magic Tricks', 'TIKTOK', 'VIDEO_VIEWS', '2026-06-15', '2026-07-29', 13000, 585000, 'ACTIVE', 'Magic & Entertainment 16-35', 'MAXIMUM_DELIVERY'),
(6, 'NYSM3 - Snapchat Magic Lens', 'SNAPCHAT', 'AWARENESS', '2026-06-20', '2026-07-29', 10000, 400000, 'ACTIVE', '13-30 Entertainment Fans', 'TARGET_COST'),
(6, 'NYSM3 - X Puzzle Campaign', 'X', 'CONSIDERATION', '2026-07-01', '2026-07-29', 7000, 203000, 'ACTIVE', 'Mystery & Thriller Fans', 'AUTO_BID'),
(6, 'NYSM3 - Reddit Mystery Clues', 'REDDIT', 'CONSIDERATION', '2026-06-25', '2026-07-29', 5000, 175000, 'ACTIVE', 'r/movies r/mystery r/magic', 'CPC');

-- =============================================================================
-- GENERATE CAMPAIGN_DAILY_METRICS (6 months of daily data)
-- Uses random generation with realistic platform-specific rates
-- =============================================================================
INSERT INTO CAMPAIGN_DAILY_METRICS
(CAMPAIGN_ID, METRIC_DATE, SPEND, IMPRESSIONS, CLICKS, CONVERSIONS, REVENUE, VIDEO_VIEWS, VIDEO_COMPLETIONS, ENGAGEMENTS, SHARES, COMMENTS, SAVES, REACH, FREQUENCY, CPM, CPC, CTR, CONVERSION_RATE, ROAS)
WITH date_series AS (
    SELECT ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1 AS day_offset
    FROM TABLE(GENERATOR(ROWCOUNT => 200))
),
campaign_dates AS (
    SELECT 
        c.CAMPAIGN_ID,
        c.PLATFORM,
        c.OBJECTIVE,
        c.DAILY_BUDGET,
        DATEADD('day', d.day_offset, c.START_DATE) AS metric_date
    FROM CAMPAIGNS c
    CROSS JOIN date_series d
    WHERE DATEADD('day', d.day_offset, c.START_DATE) <= LEAST(c.END_DATE, CURRENT_DATE())
),
raw_metrics AS (
    SELECT 
        cd.CAMPAIGN_ID,
        cd.metric_date,
        ROUND(cd.DAILY_BUDGET * (0.7 + UNIFORM(0::FLOAT, 0.6::FLOAT, RANDOM())), 2) AS spend,
        CASE cd.PLATFORM 
            WHEN 'META' THEN UNIFORM(5::FLOAT, 9::FLOAT, RANDOM())
            WHEN 'TIKTOK' THEN UNIFORM(3::FLOAT, 7::FLOAT, RANDOM())
            WHEN 'SNAPCHAT' THEN UNIFORM(6::FLOAT, 11::FLOAT, RANDOM())
            WHEN 'REDDIT' THEN UNIFORM(8::FLOAT, 14::FLOAT, RANDOM())
            WHEN 'X' THEN UNIFORM(6::FLOAT, 12::FLOAT, RANDOM())
        END AS cpm_rate,
        CASE cd.PLATFORM 
            WHEN 'META' THEN UNIFORM(0.008::FLOAT, 0.025::FLOAT, RANDOM())
            WHEN 'TIKTOK' THEN UNIFORM(0.005::FLOAT, 0.018::FLOAT, RANDOM())
            WHEN 'SNAPCHAT' THEN UNIFORM(0.006::FLOAT, 0.020::FLOAT, RANDOM())
            WHEN 'REDDIT' THEN UNIFORM(0.010::FLOAT, 0.035::FLOAT, RANDOM())
            WHEN 'X' THEN UNIFORM(0.007::FLOAT, 0.022::FLOAT, RANDOM())
        END AS ctr_rate,
        CASE cd.OBJECTIVE
            WHEN 'CONVERSIONS' THEN UNIFORM(0.04::FLOAT, 0.12::FLOAT, RANDOM())
            WHEN 'AWARENESS' THEN UNIFORM(0.01::FLOAT, 0.04::FLOAT, RANDOM())
            WHEN 'CONSIDERATION' THEN UNIFORM(0.02::FLOAT, 0.07::FLOAT, RANDOM())
            WHEN 'VIDEO_VIEWS' THEN UNIFORM(0.015::FLOAT, 0.05::FLOAT, RANDOM())
        END AS conv_rate,
        UNIFORM(1.5::FLOAT, 8.0::FLOAT, RANDOM()) AS roas_mult,
        CASE WHEN cd.OBJECTIVE = 'VIDEO_VIEWS' OR cd.PLATFORM = 'TIKTOK' 
            THEN UNIFORM(0.3::FLOAT, 0.7::FLOAT, RANDOM())
            ELSE UNIFORM(0.05::FLOAT, 0.2::FLOAT, RANDOM())
        END AS vid_rate,
        UNIFORM(0.01::FLOAT, 0.06::FLOAT, RANDOM()) AS eng_rate
    FROM campaign_dates cd
)
SELECT 
    CAMPAIGN_ID,
    metric_date,
    spend,
    ROUND(spend * 1000 / cpm_rate) AS impressions,
    ROUND(ROUND(spend * 1000 / cpm_rate) * ctr_rate) AS clicks,
    ROUND(ROUND(ROUND(spend * 1000 / cpm_rate) * ctr_rate) * conv_rate) AS conversions,
    ROUND(spend * roas_mult, 2) AS revenue,
    ROUND(ROUND(spend * 1000 / cpm_rate) * vid_rate) AS video_views,
    ROUND(ROUND(ROUND(spend * 1000 / cpm_rate) * vid_rate) * UNIFORM(0.2::FLOAT, 0.6::FLOAT, RANDOM())) AS video_completions,
    ROUND(ROUND(spend * 1000 / cpm_rate) * eng_rate) AS engagements,
    ROUND(ROUND(ROUND(spend * 1000 / cpm_rate) * eng_rate) * UNIFORM(0.05::FLOAT, 0.25::FLOAT, RANDOM())) AS shares,
    ROUND(ROUND(ROUND(spend * 1000 / cpm_rate) * eng_rate) * UNIFORM(0.1::FLOAT, 0.4::FLOAT, RANDOM())) AS comments,
    ROUND(ROUND(ROUND(spend * 1000 / cpm_rate) * eng_rate) * UNIFORM(0.05::FLOAT, 0.15::FLOAT, RANDOM())) AS saves,
    ROUND(ROUND(spend * 1000 / cpm_rate) * UNIFORM(0.6::FLOAT, 0.9::FLOAT, RANDOM())) AS reach,
    ROUND(ROUND(spend * 1000 / cpm_rate) / NULLIF(ROUND(ROUND(spend * 1000 / cpm_rate) * UNIFORM(0.6::FLOAT, 0.9::FLOAT, RANDOM())), 0), 4) AS frequency,
    ROUND(cpm_rate, 4) AS cpm,
    ROUND(spend / NULLIF(ROUND(ROUND(spend * 1000 / cpm_rate) * ctr_rate), 0), 4) AS cpc,
    ROUND(ctr_rate, 6) AS ctr,
    ROUND(conv_rate, 6) AS conversion_rate,
    ROUND(roas_mult, 4) AS roas
FROM raw_metrics;

-- =============================================================================
-- GENERATE AUDIENCE_SEGMENTS
-- =============================================================================
INSERT INTO AUDIENCE_SEGMENTS
(CAMPAIGN_ID, SEGMENT_TYPE, SEGMENT_VALUE, IMPRESSIONS, CLICKS, CONVERSIONS, SPEND, REVENUE, CTR, CONVERSION_RATE, ROAS, DATE_RANGE_START, DATE_RANGE_END)
WITH segments AS (
    SELECT column1 AS segment_type, column2 AS segment_value FROM VALUES
    ('AGE', '18-24'), ('AGE', '25-34'), ('AGE', '35-44'), ('AGE', '45-54'), ('AGE', '55+'),
    ('GENDER', 'Male'), ('GENDER', 'Female'), ('GENDER', 'Non-Binary'),
    ('INTEREST', 'Action Movies'), ('INTEREST', 'Horror'), ('INTEREST', 'Sci-Fi'), ('INTEREST', 'Thriller'), ('INTEREST', 'Entertainment'), ('INTEREST', 'Gaming'),
    ('GEO', 'US - Northeast'), ('GEO', 'US - West'), ('GEO', 'US - South'), ('GEO', 'US - Midwest'), ('GEO', 'UK'), ('GEO', 'Canada'),
    ('DEVICE', 'Mobile'), ('DEVICE', 'Desktop'), ('DEVICE', 'Tablet')
)
SELECT 
    c.CAMPAIGN_ID,
    s.segment_type,
    s.segment_value,
    ROUND(UNIFORM(50000::FLOAT, 2000000::FLOAT, RANDOM())) AS impressions,
    ROUND(UNIFORM(500::FLOAT, 40000::FLOAT, RANDOM())) AS clicks,
    ROUND(UNIFORM(10::FLOAT, 1500::FLOAT, RANDOM())) AS conversions,
    ROUND(UNIFORM(1000::FLOAT, 50000::FLOAT, RANDOM()), 2) AS spend,
    ROUND(UNIFORM(2000::FLOAT, 200000::FLOAT, RANDOM()), 2) AS revenue,
    ROUND(UNIFORM(0.005::FLOAT, 0.04::FLOAT, RANDOM()), 6) AS ctr,
    ROUND(UNIFORM(0.01::FLOAT, 0.15::FLOAT, RANDOM()), 6) AS conversion_rate,
    ROUND(UNIFORM(1.5::FLOAT, 9.0::FLOAT, RANDOM()), 4) AS roas,
    c.START_DATE,
    LEAST(c.END_DATE, CURRENT_DATE())
FROM CAMPAIGNS c
CROSS JOIN segments s;

-- =============================================================================
-- GENERATE CREATIVE_PERFORMANCE
-- =============================================================================
INSERT INTO CREATIVE_PERFORMANCE
(CAMPAIGN_ID, CREATIVE_NAME, AD_FORMAT, CREATIVE_TYPE, HEADLINE, CALL_TO_ACTION, IMPRESSIONS, CLICKS, CONVERSIONS, SPEND, VIDEO_VIEWS, VIDEO_COMPLETION_RATE, ENGAGEMENT_RATE, CTR)
WITH creative_combos AS (
    SELECT c.CAMPAIGN_ID, c.CAMPAIGN_NAME, c.PLATFORM,
           f.column1 AS ad_format, t.column1 AS creative_type, cta.column1 AS call_to_action
    FROM CAMPAIGNS c
    CROSS JOIN (SELECT column1 FROM VALUES ('VIDEO'), ('IMAGE'), ('CAROUSEL'), ('STORY')) f
    CROSS JOIN (SELECT column1 FROM VALUES ('TRAILER'), ('BTS'), ('POSTER'), ('UGC')) t
    CROSS JOIN (SELECT column1 FROM VALUES ('Watch Now'), ('Get Tickets'), ('Learn More')) cta
    WHERE UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) > 0.7
)
SELECT 
    CAMPAIGN_ID,
    CAMPAIGN_NAME || ' - ' || ad_format || ' ' || creative_type AS creative_name,
    ad_format,
    creative_type,
    'Experience the thrill - ' || CAMPAIGN_NAME AS headline,
    call_to_action,
    ROUND(UNIFORM(100000::FLOAT, 5000000::FLOAT, RANDOM())) AS impressions,
    ROUND(UNIFORM(1000::FLOAT, 80000::FLOAT, RANDOM())) AS clicks,
    ROUND(UNIFORM(20::FLOAT, 3000::FLOAT, RANDOM())) AS conversions,
    ROUND(UNIFORM(500::FLOAT, 30000::FLOAT, RANDOM()), 2) AS spend,
    ROUND(UNIFORM(10000::FLOAT, 2000000::FLOAT, RANDOM())) AS video_views,
    ROUND(UNIFORM(0.15::FLOAT, 0.75::FLOAT, RANDOM()), 4) AS video_completion_rate,
    ROUND(UNIFORM(0.01::FLOAT, 0.08::FLOAT, RANDOM()), 6) AS engagement_rate,
    ROUND(UNIFORM(0.005::FLOAT, 0.035::FLOAT, RANDOM()), 6) AS ctr
FROM creative_combos;
