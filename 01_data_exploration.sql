-- ============================================================================
-- 01_DATA_EXPLORATION.SQL
-- Supply Chain Process Improvement Analysis
-- Purpose: Analyze data from multiple stakeholders to identify network patterns
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: NETWORK OVERVIEW
-- ----------------------------------------------------------------------------

-- Total transactions across distribution network
SELECT 
    COUNT(*) AS total_sessions,
    COUNT(DISTINCT fullVisitorId) AS unique_customers,
    MIN(date) AS earliest_date,
    MAX(date) AS latest_date,
    SUM(IFNULL(totals.transactions, 0)) AS total_transactions
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801';

-- Result: 903,653 sessions, 12,115 transactions


-- ----------------------------------------------------------------------------
-- SECTION 2: CHANNEL PERFORMANCE (Network Efficiency)
-- ----------------------------------------------------------------------------

-- Analyze data from multiple channels to identify inefficiencies
SELECT 
    channelGrouping AS channel,
    COUNT(*) AS sessions,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS traffic_share_pct,
    SUM(IFNULL(totals.transactions, 0)) AS transactions,
    ROUND(SUM(IFNULL(totals.transactions, 0)) * 100.0 / 
          SUM(SUM(IFNULL(totals.transactions, 0))) OVER(), 2) AS transaction_share_pct
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY channelGrouping
ORDER BY sessions DESC;

-- Identifies areas of opportunity to improve network efficiencies


-- ----------------------------------------------------------------------------
-- SECTION 3: MONTHLY VOLUME TRENDS
-- ----------------------------------------------------------------------------

-- Monthly patterns for process planning
SELECT 
    SUBSTR(date, 1, 6) AS month,
    COUNT(*) AS sessions,
    SUM(IFNULL(totals.transactions, 0)) AS transactions,
    ROUND(SUM(IFNULL(totals.totalTransactionRevenue, 0)) / 1000000, 2) AS revenue_usd
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY month
ORDER BY month;


-- ----------------------------------------------------------------------------
-- SECTION 4: CUSTOMER TYPE BREAKDOWN
-- ----------------------------------------------------------------------------

-- New vs Returning for process segmentation
SELECT 
    CASE WHEN totals.newVisits = 1 THEN 'New Customer' ELSE 'Returning Customer' END AS customer_type,
    COUNT(*) AS sessions,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pct_of_sessions,
    SUM(IFNULL(totals.transactions, 0)) AS transactions
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY customer_type;


-- ----------------------------------------------------------------------------
-- SECTION 5: DATA QUALITY CHECKS
-- ----------------------------------------------------------------------------

-- Verify data integrity for analysis
SELECT 
    COUNTIF(fullVisitorId IS NULL) AS null_customer_id,
    COUNTIF(date IS NULL) AS null_date,
    COUNTIF(channelGrouping IS NULL) AS null_channel,
    COUNTIF(totals.transactions IS NULL) AS null_transactions
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801';

-- Result: No critical nulls - data quality verified
