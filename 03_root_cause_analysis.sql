-- ============================================================================
-- 03_ROOT_CAUSE_ANALYSIS.SQL
-- Supply Chain Process Improvement Analysis
-- Purpose: Research and analyze root cause of exceptions and inefficiencies
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: LOW-PERFORMING CHANNEL ROOT CAUSE (Social)
-- ----------------------------------------------------------------------------

-- Deep-dive into Social channel exceptions
SELECT 
    trafficSource.source,
    COUNT(*) AS sessions,
    SUM(IFNULL(totals.transactions, 0)) AS transactions,
    ROUND(SUM(IFNULL(totals.transactions, 0)) * 100.0 / COUNT(*), 4) AS conversion_rate_pct,
    ROUND(COUNTIF(totals.bounces = 1) * 100.0 / COUNT(*), 2) AS bounce_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  AND channelGrouping = 'Social'
GROUP BY trafficSource.source
ORDER BY sessions DESC
LIMIT 10;

-- ROOT CAUSE: Social sources have high bounce rates = wrong audience targeting


-- ----------------------------------------------------------------------------
-- SECTION 2: HIGH-PERFORMING CHANNEL ANALYSIS (Referral)
-- ----------------------------------------------------------------------------

-- Identify what makes Referral channel efficient
SELECT 
    trafficSource.source,
    COUNT(*) AS sessions,
    SUM(IFNULL(totals.transactions, 0)) AS transactions,
    ROUND(SUM(IFNULL(totals.transactions, 0)) * 100.0 / COUNT(*), 2) AS conversion_rate_pct,
    ROUND(SUM(IFNULL(totals.totalTransactionRevenue, 0)) / 1000000, 2) AS revenue_usd
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  AND channelGrouping = 'Referral'
GROUP BY trafficSource.source
HAVING sessions > 100
ORDER BY conversion_rate_pct DESC
LIMIT 10;

-- Identifies best practices to replicate across network


-- ----------------------------------------------------------------------------
-- SECTION 3: CUSTOMER DROP-OFF ROOT CAUSE
-- ----------------------------------------------------------------------------

-- Analyze where customers drop off in the process
SELECT 
    CASE 
        WHEN totals.pageviews = 1 THEN '1 - Single page (Immediate drop-off)'
        WHEN totals.pageviews BETWEEN 2 AND 3 THEN '2 - Early drop-off (2-3 pages)'
        WHEN totals.pageviews BETWEEN 4 AND 6 THEN '3 - Mid-process (4-6 pages)'
        WHEN totals.pageviews BETWEEN 7 AND 10 THEN '4 - Late-process (7-10 pages)'
        ELSE '5 - Completed flow (11+ pages)'
    END AS process_stage,
    COUNT(*) AS sessions,
    SUM(IFNULL(totals.transactions, 0)) AS transactions,
    ROUND(SUM(IFNULL(totals.transactions, 0)) * 100.0 / COUNT(*), 2) AS conversion_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY process_stage
ORDER BY process_stage;

-- ROOT CAUSE: Most drop-offs happen at single page (bounce) = immediate exception


-- ----------------------------------------------------------------------------
-- SECTION 4: GEOGRAPHIC EXCEPTIONS
-- ----------------------------------------------------------------------------

-- Identify geographic areas with process inefficiencies
SELECT 
    geoNetwork.country,
    COUNT(*) AS sessions,
    SUM(IFNULL(totals.transactions, 0)) AS transactions,
    ROUND(SUM(IFNULL(totals.transactions, 0)) * 100.0 / COUNT(*), 2) AS conversion_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY geoNetwork.country
HAVING sessions > 1000
ORDER BY conversion_rate_pct ASC
LIMIT 10;

-- Shows regions with lowest process efficiency for targeted improvement


-- ----------------------------------------------------------------------------
-- SECTION 5: CHANNEL + DEVICE EXCEPTION CROSS-TAB
-- ----------------------------------------------------------------------------

-- Identify worst-performing segment combinations
SELECT 
    device.deviceCategory,
    channelGrouping AS channel,
    COUNT(*) AS sessions,
    SUM(IFNULL(totals.transactions, 0)) AS transactions,
    ROUND(SUM(IFNULL(totals.transactions, 0)) * 100.0 / COUNT(*), 3) AS conversion_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY device.deviceCategory, channelGrouping
HAVING sessions > 1000
ORDER BY conversion_rate_pct ASC
LIMIT 10;

-- ROOT CAUSE: Mobile + Social combination has highest exception rate
