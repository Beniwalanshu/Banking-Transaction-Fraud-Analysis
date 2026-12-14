# Banking Transaction & Fraud Risk Analysis (MySQL)

Relational **MySQL & Forensic SQL Analytics** project analyzing **3,500 Indian banking transactions** across **520 customer accounts** and **25 merchant categories** to detect high-value odd-hour anomalies, geo-location mismatches, and high-risk offshore merchant exposure.

---

## Executive Fraud & Risk Analytics Summary

| Metric | Value | Risk & Compliance Insight |
| :--- | :--- | :--- |
| **Total Transactions Audited** | **3,500 Transactions** | Across UPI, Credit/Debit Cards, IMPS/NEFT & ATM |
| **Confirmed Fraud Cases** | **154 Alerts (4.40%)** | Concentrated in Credit Card & IMPS/NEFT channels |
| **Total Fraud Exposure** | **₹12,965,981 (₹129.66 L)** | Driven by offshore digital & luxury merchant spikes |
| **Fraud Prevented (Auto-Blocked)** | **₹6,375,100 (49.2%)** | Real-time rule triggers block transactions with `risk_score >= 82` |
| **Residual Net Fraud Loss** | **₹6,590,881 (₹65.91 L)** | Flagged for post-transaction chargeback & KYC review |

---

## Visual Fraud Intelligence & Pattern Analysis

### 1. Fraud Exposure & Incidence Rate by Payment Channel
![Channel Fraud Exposure](images/channel_fraud_exposure.png)

### 2. 24-Hour Fraud Spike Window (Midnight Anomaly Detection)
![Hourly Fraud Spikes](images/hourly_fraud_spikes.png)

### 3. Fraud Attack Typologies & Interception Share
![Fraud Patterns and Prevention](images/fraud_patterns_and_prevention.png)

### 4. Risk Score Distribution (Legitimate vs. Fraudulent)
![Risk Score Distribution](images/risk_score_distribution.png)

---

## Forensic SQL Highlights (`sql/banking_fraud_schema_and_queries.sql`)

* **4-Table Normalized Banking Schema:** Enforces referential integrity across `customers`, `accounts`, `merchants`, and `transactions`.
* **Midnight High-Value Rule:** Isolates transactions occurring between `00:00` and `04:59` exceeding ₹25,000 (`HOUR(txn_timestamp) BETWEEN 0 AND 4`).
* **Geo-Mismatch & Window Ranking:** Joins customer home cities against transaction locations (`t.txn_city <> c.home_city`) and ranks compromised accounts using `DENSE_RANK() OVER (ORDER BY Total_Flagged_INR DESC)`.

---

## Project Structure

```text
Banking-Transaction-Fraud-Analysis/
├── data/
│   ├── customers.csv                            # 400 banking customers & KYC risk tiers
│   ├── accounts.csv                             # 520 Savings, Current & Salary accounts
│   ├── merchants.csv                            # 25 domestic & offshore merchant profiles
│   └── transactions.csv                         # 3,500 labeled banking transactions
├── images/
│   ├── channel_fraud_exposure.png               # Channel fraud exposure & rate chart
│   ├── hourly_fraud_spikes.png                  # 24-hour fraud spike distribution
│   ├── fraud_patterns_and_prevention.png        # Attack typologies & blocked share
│   └── risk_score_distribution.png              # Risk score separation histogram
├── reports/
│   └── channel_fraud_summary.csv                # Exported SQL channel fraud report
├── scripts/
│   └── run_fraud_detection.py                   # Python SQL runner for local execution
├── sql/
│   └── banking_fraud_schema_and_queries.sql     # MySQL 8.0 DDL & 6 forensic SQL queries
└── README.md                                    # Executive risk summary & visual report
```

---

## How to Run Locally

1. **Execute SQL Fraud Queries via Python (No MySQL Server Required):**
   ```bash
   python scripts/run_fraud_detection.py
   ```
2. **Run in MySQL Workbench:**
   Execute `sql/banking_fraud_schema_and_queries.sql` to create `banking_fraud_db` and import the CSV datasets from `data/`.
