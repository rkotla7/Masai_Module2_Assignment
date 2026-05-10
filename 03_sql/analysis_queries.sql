-- QuickPay FinTech Operations - SQL Business Analysis
-- All queries use: cleaned_transactions (ct), merchant_master (mm), users (u)
-- Table: cleaned_transactions with columns:
--   transaction_id, transaction_date, merchant_id, merchant_name, merchant_category,
--   account_manager, raw_amount, currency, amount_usd, status, risk_score,
--   gateway_region, user_id, payment_method, high_value_flag, high_risk_flag


-- Q1
-- Count transactions by status
SELECT
    status,
    COUNT(transaction_id) AS transaction_count,
    ROUND(COUNT(transaction_id) * 100.0 / SUM(COUNT(transaction_id)) OVER (), 2) AS pct_of_total
FROM cleaned_transactions
GROUP BY status
ORDER BY transaction_count DESC;


-- Q2
-- Calculate total captured GMV by merchant
SELECT
    ct.merchant_id,
    ct.merchant_name,
    ct.merchant_category,
    ct.gateway_region,
    ROUND(SUM(ct.amount_usd), 2) AS total_captured_gmv_usd,
    COUNT(ct.transaction_id) AS captured_transaction_count
FROM cleaned_transactions ct
WHERE ct.status = 'captured'
GROUP BY ct.merchant_id, ct.merchant_name, ct.merchant_category, ct.gateway_region
ORDER BY total_captured_gmv_usd DESC;


-- Q3
-- Top 10 merchants by captured GMV
SELECT
    ROW_NUMBER() OVER (ORDER BY SUM(amount_usd) DESC) AS rank,
    merchant_id,
    merchant_name,
    merchant_category,
    gateway_region,
    ROUND(SUM(amount_usd), 2) AS captured_gmv_usd,
    COUNT(transaction_id) AS txn_count
FROM cleaned_transactions
WHERE status = 'captured'
GROUP BY merchant_id, merchant_name, merchant_category, gateway_region
ORDER BY captured_gmv_usd DESC
LIMIT 10;


-- Q4
-- Daily GMV and successful (captured) transaction count
SELECT
    transaction_date,
    COUNT(transaction_id) AS total_transactions,
    COUNT(CASE WHEN status = 'captured' THEN 1 END) AS successful_transactions,
    ROUND(SUM(amount_usd), 2) AS total_gmv_usd,
    ROUND(SUM(CASE WHEN status = 'captured' THEN amount_usd ELSE 0 END), 2) AS captured_gmv_usd,
    COUNT(CASE WHEN status = 'failed' THEN 1 END) AS failed_transactions,
    COUNT(CASE WHEN status = 'chargeback' THEN 1 END) AS chargeback_transactions
FROM cleaned_transactions
GROUP BY transaction_date
ORDER BY transaction_date;


-- Q5
-- Merchants with chargeback ratio above 1%
SELECT
    merchant_id,
    merchant_name,
    merchant_category,
    COUNT(transaction_id) AS total_transactions,
    COUNT(CASE WHEN status = 'chargeback' THEN 1 END) AS chargeback_count,
    ROUND(
        COUNT(CASE WHEN status = 'chargeback' THEN 1 END) * 100.0 / COUNT(transaction_id),
        2
    ) AS chargeback_rate_pct,
    ROUND(SUM(CASE WHEN status = 'chargeback' THEN amount_usd ELSE 0 END), 2) AS chargeback_amount_usd
FROM cleaned_transactions
GROUP BY merchant_id, merchant_name, merchant_category
HAVING ROUND(
    COUNT(CASE WHEN status = 'chargeback' THEN 1 END) * 100.0 / COUNT(transaction_id),
    2
) > 1.0
ORDER BY chargeback_rate_pct DESC;


-- Q6
-- Regions with average risk score above 50 and more than 20 transactions
SELECT
    gateway_region,
    COUNT(transaction_id) AS transaction_count,
    ROUND(AVG(risk_score), 2) AS avg_risk_score,
    ROUND(SUM(amount_usd), 2) AS total_gmv_usd,
    COUNT(CASE WHEN status = 'chargeback' THEN 1 END) AS chargeback_count,
    SUM(high_risk_flag) AS high_risk_transactions
FROM cleaned_transactions
WHERE risk_score IS NOT NULL
GROUP BY gateway_region
HAVING AVG(risk_score) > 50
   AND COUNT(transaction_id) > 20
ORDER BY avg_risk_score DESC;


-- Q7
-- Users with 3 or more failed or chargeback transactions on the same day
SELECT
    ct.user_id,
    u.user_name,
    u.user_region,
    u.risk_tier,
    ct.transaction_date,
    COUNT(ct.transaction_id) AS failed_or_chargeback_count,
    SUM(ct.amount_usd) AS total_amount_usd,
    STRING_AGG(ct.transaction_id, ', ') AS transaction_ids
FROM cleaned_transactions ct
LEFT JOIN users u ON ct.user_id = u.user_id
WHERE ct.status IN ('failed', 'chargeback')
GROUP BY ct.user_id, u.user_name, u.user_region, u.risk_tier, ct.transaction_date
HAVING COUNT(ct.transaction_id) >= 3
ORDER BY failed_or_chargeback_count DESC, ct.transaction_date;


-- Q8
-- Chargeback count, unique affected users, and chargeback amount by merchant
SELECT
    ct.merchant_id,
    ct.merchant_name,
    ct.merchant_category,
    mm.account_manager,
    COUNT(ct.transaction_id) AS chargeback_count,
    COUNT(DISTINCT ct.user_id) AS unique_affected_users,
    ROUND(SUM(ct.amount_usd), 2) AS total_chargeback_amount_usd,
    ROUND(AVG(ct.amount_usd), 2) AS avg_chargeback_amount_usd,
    ROUND(
        COUNT(ct.transaction_id) * 100.0 /
        (SELECT COUNT(*) FROM cleaned_transactions ct2 WHERE ct2.merchant_id = ct.merchant_id),
        2
    ) AS chargeback_rate_pct
FROM cleaned_transactions ct
LEFT JOIN merchant_master mm ON ct.merchant_id = mm.merchant_id
WHERE ct.status = 'chargeback'
GROUP BY ct.merchant_id, ct.merchant_name, ct.merchant_category, mm.account_manager
ORDER BY chargeback_count DESC, total_chargeback_amount_usd DESC;
