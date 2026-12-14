import os
import sqlite3
import pandas as pd

conn = sqlite3.connect(":memory:")
for tbl in ["customers", "accounts", "merchants", "transactions"]:
    pd.read_csv(f"data/{tbl}.csv").to_sql(tbl, conn, index=False)

print("=== BANKING TRANSACTION FRAUD & RISK ANALYTICS ===")

q1 = """
SELECT 
    COUNT(*) AS Total_Transactions,
    SUM(is_fraud) AS Fraud_Transactions,
    ROUND(SUM(is_fraud) * 100.0 / COUNT(*), 2) AS Fraud_Rate_Pct,
    ROUND(SUM(CASE WHEN is_fraud = 1 THEN amount_inr ELSE 0 END), 2) AS Total_Fraud_Exposure_INR,
    ROUND(SUM(CASE WHEN is_fraud = 1 AND txn_status = 'Blocked' THEN amount_inr ELSE 0 END), 2) AS Fraud_Prevented_INR,
    ROUND(SUM(CASE WHEN is_fraud = 1 AND txn_status = 'Completed' THEN amount_inr ELSE 0 END), 2) AS Net_Fraud_Loss_INR
FROM transactions;
"""
print("\n1. Executive Fraud Exposure & Prevention:")
print(pd.read_sql_query(q1, conn).to_string(index=False))

q2 = """
SELECT 
    payment_channel AS Channel,
    COUNT(*) AS Total_Txns,
    SUM(is_fraud) AS Fraud_Count,
    ROUND(SUM(is_fraud) * 100.0 / COUNT(*), 2) AS Fraud_Rate_Pct,
    ROUND(SUM(CASE WHEN is_fraud = 1 THEN amount_inr ELSE 0 END), 2) AS Fraud_Exposure_INR
FROM transactions
GROUP BY payment_channel
ORDER BY Fraud_Exposure_INR DESC;
"""
ch_df = pd.read_sql_query(q2, conn)
print("\n2. Fraud Breakdown by Payment Channel:")
print(ch_df.to_string(index=False))

q3 = """
SELECT 
    fraud_pattern AS Pattern,
    COUNT(*) AS Cases,
    ROUND(SUM(amount_inr), 2) AS Total_Exposure_INR,
    SUM(CASE WHEN txn_status = 'Blocked' THEN 1 ELSE 0 END) AS Blocked_Count
FROM transactions
WHERE is_fraud = 1
GROUP BY fraud_pattern
ORDER BY Total_Exposure_INR DESC;
"""
print("\n3. Detected Fraud Typologies:")
print(pd.read_sql_query(q3, conn).to_string(index=False))

q4 = """
SELECT 
    t.account_id,
    c.full_name,
    c.kyc_status,
    COUNT(*) AS Fraud_Hits,
    ROUND(SUM(t.amount_inr), 2) AS Flagged_INR,
    MAX(t.risk_score) AS Max_Risk_Score
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
WHERE t.is_fraud = 1
GROUP BY t.account_id, c.full_name, c.kyc_status
ORDER BY Flagged_INR DESC
LIMIT 5;
"""
top_risk = pd.read_sql_query(q4, conn)
print("\n4. Top 5 High-Risk Flagged Accounts:")
print(top_risk.to_string(index=False))

os.makedirs("reports", exist_ok=True)
ch_df.to_csv("reports/channel_fraud_summary.csv", index=False)
print("\nExported channel fraud report to reports/channel_fraud_summary.csv")
conn.close()
