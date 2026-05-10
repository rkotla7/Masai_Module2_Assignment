# QuickPay FinTech Operations — Case Study Submission

## Student Information

| Field | Details |
|---|---|
| **Student Name** | KOTLA RAJA RAVITEJA |
| **Student ID** | bitsom_ftai_2601075 |
| **GitHub Repository** | https://github.com/rkotla7/Masai_Module2_Assignment.git |

---

## Project Overview

This repository contains the complete submission for the QuickPay FinTech Operations Case Study. The project involves cleaning raw transaction data, performing SQL business analysis, building a Python reconciliation pipeline, normalizing API JSON data, and creating a business monitoring dashboard.

---

## Repository Structure

```
quickpay-fintech-case-study/
├── README.md
├── 01_data/
│   ├── raw/                          # Original input files
│   │   ├── transactions_raw.csv
│   │   ├── merchant_master.csv
│   │   ├── users.csv
│   │   ├── ledger.csv
│   │   ├── gateway.csv
│   │   ├── exchange_rates.csv
│   │   └── api_response_sample.json
│   └── processed/                    # Generated output files
│       ├── cleaned_transactions.csv
│       ├── merchant_risk_summary.csv
│       ├── missing_in_gateway.csv
│       ├── missing_in_ledger.csv
│       ├── amount_mismatches.csv
│       ├── status_mismatches.csv
│       ├── reconciliation_report.csv
│       ├── api_normalized.csv
│       ├── daily_summary.csv
│       ├── payment_method_breakdown.csv
│       ├── region_breakdown.csv
│       └── merchant_performance_summary.csv
├── 02_spreadsheet/
│   ├── spreadsheet_workbook.xlsx     # Excel workbook with 5 sheets
│   └── spreadsheet_answers.md        # Written documentation
├── 03_sql/
│   ├── analysis_queries.sql          # 8 SQL queries (Q1–Q8)
│   └── sql_answers.md                # Query explanations + results
├── 04_python/
│   ├── fintech_pipeline.ipynb        # Full Python notebook
│   └── summary_metrics.json          # Reconciliation metrics
└── 05_visualization/
    └── dashboard_link.txt            # Looker Studio public link
```

---

## Run Instructions

### Prerequisites
```bash
pip install pandas numpy openpyxl duckdb
```

### Step 1: Run the Python Pipeline
```bash
jupyter notebook 04_python/fintech_pipeline.ipynb
```
Run all cells top to bottom. All processed output files will be generated in `01_data/processed/`.

### Step 2: View the Excel Workbook
Open `02_spreadsheet/spreadsheet_workbook.xlsx` in Excel or LibreOffice. It contains:
- **Sheet 1**: Raw Transactions (original data)
- **Sheet 2**: Exchange Rates (reference)
- **Sheet 3**: Cleaned Transactions (with high_value_flag, high_risk_flag highlighted)
- **Sheet 4**: Merchant Risk Summary (chargeback rates color-coded)
- **Sheet 5**: Business Logic (formula documentation)

### Step 3: Run SQL Queries
Use any SQL engine (SQLite, DuckDB, PostgreSQL). Load `cleaned_transactions.csv` as the main table.
```bash
# Using DuckDB CLI:
duckdb -c "SELECT * FROM read_csv_auto('01_data/processed/cleaned_transactions.csv') LIMIT 5;"
```

### Step 4: View Dashboard
Open the link in `05_visualization/dashboard_link.txt` in any browser (no login required).

---

## Key Findings Summary

### Part 1 — Data Cleaning
- **30 raw transactions** → **30 cleaned transactions** (no rows removed)
- **5 merchants** identified after name normalization
- **7 high-value transactions** flagged (APAC: >$5K, EU: >$6K, US: >$7K)
- **9 high-risk transactions** flagged (risk_score ≥ 70 or chargeback status)
- **Top region by GMV**: APAC ($82,594)
- **Top merchant by captured GMV**: Beta Stores ($33,431)

### Part 2 — SQL Analysis
- 63.33% of transactions successfully captured
- Eco Home has the highest chargeback rate (50%)
- APAC is the only region with avg risk > 50 AND > 20 transactions (avg risk: 65.48)
- U008 (Ishaan Verma) made 4 failed/chargeback transactions in a single day — high fraud risk

### Part 3 — Reconciliation
| Issue Type | Count | Severity |
|---|---|---|
| Missing in Gateway | 2 | HIGH |
| Missing in Ledger | 1 | MEDIUM |
| Amount Mismatch | 2 | MEDIUM |
| Status Mismatch | 1 | CRITICAL |
| **Total** | **6** | — |

- **Amount at risk**: $4,610.00
- **Critical**: R005 ($7,200) shows SUCCESS in ledger but FAILED in gateway

### Part 4 — JSON Normalization
- Flattened 2 batches × 3 settlements = **6 rows** from nested JSON
- Added merchant context, bank details, and parsed timestamps

---

## Tools Used

| Tool | Purpose |
|---|---|
| Python 3.11 | Core scripting language |
| Pandas | Data manipulation and cleaning |
| NumPy | Numerical operations |
| OpenPyXL | Excel workbook creation |
| DuckDB | In-process SQL execution |
| Jupyter Notebook | Interactive pipeline documentation |
| JSON (stdlib) | API response normalization |
| Google Looker Studio | Dashboard visualization |
| Excel / LibreOffice | Spreadsheet workbook |
