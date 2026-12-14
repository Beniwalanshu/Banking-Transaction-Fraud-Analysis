-- Banking Transaction & Fraud Risk Analysis (MySQL 8.0+ / MySQL Workbench)
-- 4-Table Relational Schema & 7 Forensic Fraud Detection Queries

CREATE DATABASE IF NOT EXISTS banking_fraud_db;
USE banking_fraud_db;

DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS merchants;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id VARCHAR(15) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    home_city VARCHAR(50) NOT NULL,
    kyc_status VARCHAR(30) NOT NULL,
    risk_profile ENUM('Low', 'Medium', 'High') DEFAULT 'Low'
);

CREATE TABLE accounts (
    account_id VARCHAR(15) PRIMARY KEY,
    customer_id VARCHAR(15) NOT NULL,
    account_type ENUM('Savings', 'Current', 'Salary') NOT NULL,
    current_balance_inr DECIMAL(14,2) NOT NULL,
    account_status ENUM('Active', 'Frozen') DEFAULT 'Active',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE merchants (
    merchant_id VARCHAR(15) PRIMARY KEY,
    merchant_name VARCHAR(100) NOT NULL,
    merchant_category VARCHAR(50) NOT NULL,
    merchant_city VARCHAR(50),
    is_high_risk_merchant TINYINT(1) DEFAULT 0
);

CREATE TABLE transactions (
    transaction_id VARCHAR(15) PRIMARY KEY,
    account_id VARCHAR(15) NOT NULL,
    merchant_id VARCHAR(15) NOT NULL,
    txn_timestamp DATETIME NOT NULL,
    payment_channel VARCHAR(30) NOT NULL,
    amount_inr DECIMAL(12,2) NOT NULL,
    txn_city VARCHAR(50),
    risk_score INT CHECK (risk_score BETWEEN 0 AND 100),
    is_fraud TINYINT(1) DEFAULT 0,
    fraud_pattern VARCHAR(60),
    txn_status ENUM('Completed', 'Blocked') NOT NULL,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id),
    FOREIGN KEY (merchant_id) REFERENCES merchants(merchant_id)
);

-- Q1. Executive Fraud Exposure & Prevention Summary
SELECT 
    COUNT(*) AS Total_Transactions,
    SUM(is_fraud) AS Fraud_Transactions,
    ROUND(SUM(is_fraud) * 100.0 / COUNT(*), 2) AS Fraud_Rate_Pct,
    ROUND(SUM(CASE WHEN is_fraud = 1 THEN amount_inr ELSE 0 END), 2) AS Total_Fraud_Exposure_INR,
    ROUND(SUM(CASE WHEN is_fraud = 1 AND txn_status = 'Blocked' THEN amount_inr ELSE 0 END), 2) AS Fraud_Prevented_INR,
    ROUND(SUM(CASE WHEN is_fraud = 1 AND txn_status = 'Completed' THEN amount_inr ELSE 0 END), 2) AS Net_Fraud_Loss_INR
FROM transactions;

-- Q2. Fraud Rate & Exposure by Payment Channel
SELECT 
    payment_channel,
    COUNT(*) AS Total_Txns,
    SUM(is_fraud) AS Fraud_Count,
    ROUND(SUM(is_fraud) * 100.0 / COUNT(*), 2) AS Fraud_Rate_Pct,
    ROUND(SUM(CASE WHEN is_fraud = 1 THEN amount_inr ELSE 0 END), 2) AS Fraud_Amount_INR
FROM transactions
GROUP BY payment_channel
ORDER BY Fraud_Amount_INR DESC;

-- Q3. High-Risk Merchant Category Fraud Breakdown
SELECT 
    m.merchant_category,
    COUNT(t.transaction_id) AS Txn_Volume,
    SUM(t.is_fraud) AS Fraud_Alerts,
    ROUND(SUM(t.is_fraud) * 100.0 / COUNT(t.transaction_id), 2) AS Fraud_Rate_Pct,
    ROUND(AVG(t.amount_inr), 2) AS Avg_Ticket_INR
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
GROUP BY m.merchant_category
ORDER BY Fraud_Alerts DESC;

-- Q4. Odd-Hour (Midnight 00:00 - 04:59) High-Value Anomaly Detection
SELECT 
    t.transaction_id, c.full_name, t.account_id, t.txn_timestamp,
    t.payment_channel, t.amount_inr, t.txn_city, t.risk_score, t.txn_status
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
WHERE HOUR(t.txn_timestamp) BETWEEN 0 AND 4
  AND t.amount_inr >= 25000
ORDER BY t.amount_inr DESC
LIMIT 15;

-- Q5. Geo-Location Mismatch Detection (Transaction City != Customer Home City)
SELECT 
    c.customer_id, c.full_name, c.home_city, t.txn_city,
    COUNT(t.transaction_id) AS Out_Of_City_Txns,
    SUM(t.is_fraud) AS Confirmed_Frauds,
    ROUND(SUM(t.amount_inr), 2) AS Total_Amount_INR
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
WHERE t.txn_city <> c.home_city
GROUP BY c.customer_id, c.full_name, c.home_city, t.txn_city
HAVING Confirmed_Frauds >= 1
ORDER BY Total_Amount_INR DESC;

-- Q6. Account-Level Fraud Velocity & Repeat Flagging (Using Window Function)
WITH flagged_accounts AS (
    SELECT 
        t.account_id,
        c.full_name,
        c.kyc_status,
        COUNT(*) AS Fraud_Hits,
        ROUND(SUM(t.amount_inr), 2) AS Total_Flagged_INR,
        MAX(t.risk_score) AS Peak_Risk_Score
    FROM transactions t
    JOIN accounts a ON t.account_id = a.account_id
    JOIN customers c ON a.customer_id = c.customer_id
    WHERE t.is_fraud = 1
    GROUP BY t.account_id, c.full_name, c.kyc_status
)
SELECT 
    *,
    DENSE_RANK() OVER (ORDER BY Total_Flagged_INR DESC) AS Risk_Rank
FROM flagged_accounts
ORDER BY Total_Flagged_INR DESC
LIMIT 10;
