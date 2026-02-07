-- ============================================================================
-- 02_PROCESS_ANALYSIS.SQL
-- Supply Chain Process Improvement Analysis
-- Purpose: Analyze process efficiency and identify areas of waste
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: CHANNEL EFFICIENCY ANALYSIS
-- ----------------------------------------------------------------------------

-- Identify process waste by channel (traffic vs transactions gap)
SELECT 
    channelGrouping AS channel,
    COUNT(*) AS sessions,
    SUM(IFNULL(totals.transactions, 0)) AS transactions,
    ROUND(SUM(IFNULL(totals.transactions, 0)) * 100.0 / COUNT(*), 3) AS conversion_rate_pct,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS traffic_share,
    ROUND(SUM(IFNULL(totals.transactions, 0)) * 100.0 / 
          SUM(SUM(IFNULL(totals.transactions, 0))) OVER(), 2) AS transaction_share,
    ROUND(SUM(IFNULL(totals.transactions, 0)) * 100.0 / 
          SUM(SUM(IFNULL(totals.transactions, 0))) OVER(), 2) - 
        ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS efficiency_gap
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY channelGrouping
ORDER BY efficiency_gap ASC;

-- KEY FINDING: Social has -23.9pp gap (25% traffic, 1.1% transactions) = WASTE
-- KEY FINDING: Referral has +34.2pp gap (11.6% traffic, 45.8% transactions) = EFFICIENT


-- ----------------------------------------------------------------------------
-- SECTION 2: CUSTOMER TYPE EFFICIENCY
-- ----------------------------------------------------------------------------

-- Process efficiency by customer segment
SELECT 
    CASE WHEN totals.newVisits = 1 THEN 'New Customer' ELSE 'Returning Customer' END AS customer_type,
    COUNT(*) AS sessions,
    SUM(IFNULL(totals.transactions, 0)) AS transactions,
    ROUND(SUM(IFNULL(totals.transactions, 0)) * 100.0 / COUNT(*), 3) AS conversion_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY customer_type;

-- KEY FINDING: Returning customers 5.5x more efficient (3.53% vs 0.64%)


-- ----------------------------------------------------------------------------
-- SECTION 3: DEVICE EFFICIENCY
-- ----------------------------------------------------------------------------

-- Process efficiency by device type
SELECT 
    device.deviceCategory,
    COUNT(*) AS sessions,
    SUM(IFNULL(totals.transactions, 0)) AS transactions,
    ROUND(SUM(IFNULL(totals.transactions, 0)) * 100.0 / COUNT(*), 3) AS conversion_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY device.deviceCategory
ORDER BY conversion_rate_pct DESC;


-- ----------------------------------------------------------------------------
-- SECTION 4: BOUNCE RATE ANALYSIS (Process Waste Indicator)
-- ----------------------------------------------------------------------------

-- Bounce rate by channel - indicates immediate process failure
SELECT 
    channelGrouping AS channel,
    COUNT(*) AS sessions,
    COUNTIF(totals.bounces = 1) AS bounces,
    ROUND(COUNTIF(totals.bounces = 1) * 100.0 / COUNT(*), 2) AS bounce_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY channelGrouping
ORDER BY bounce_rate_pct DESC;

-- High bounce rate = process waste (customer leaves immediately)


-- ----------------------------------------------------------------------------
-- SECTION 5: MONTHLY EFFICIENCY TRENDS
-- ----------------------------------------------------------------------------

-- Track process efficiency over time
SELECT 
    SUBSTR(date, 1, 6) AS month,
    COUNT(*) AS sessions,
    SUM(IFNULL(totals.transactions, 0)) AS transactions,
    ROUND(SUM(IFNULL(totals.transactions, 0)) * 100.0 / COUNT(*), 3) AS conversion_rate_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY month
ORDER BY month;

-- Use for: Monitoring continuous improvement progress
