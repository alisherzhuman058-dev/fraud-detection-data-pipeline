# Fraud Detection Data Pipeline

ETL pipeline and SQL analytics for fraud detection using the PaySim synthetic financial dataset.

## Project Overview

This pet project was built as a portfolio piece for a Junior Data Engineer position.
It demonstrates core data engineering skills: database design, ETL pipeline development, and SQL analytics.

## Dataset

- **Source:** [PaySim - Synthetic Financial Dataset](https://www.kaggle.com/datasets/ealaxi/paysim1)
- **Size:** 6,362,620 transactions
- **Domain:** Mobile money fraud detection

## Tech Stack

- **Database:** MySQL 8.0
- **Language:** Python 3.13
- **Libraries:** pandas, SQLAlchemy, python-dotenv
- **Tools:** MySQL Workbench, VS Code, Git

## Database Schema

| Table | Description |
|-------|-------------|
| `staging_paysim` | Raw data loaded from CSV |
| `transactions` | Cleaned and transformed transactions |
| `accounts` | Account dimension table |
| `clients` | Client dimension table |
| `calendar_dim` | Date/time dimension table |

## ETL Pipeline

`nbk_fraud_portfolio.py` implements a simple ETL pipeline:

- **Extract:** Reads CSV file with 6.3M rows using pandas
- **Transform:** Renames columns, casts types, calculates fraud statistics
- **Validate:** Connects to MySQL and verifies data quality

```bash
python nbk_fraud_portfolio.py
```

## SQL Analytics

`queries.sql` contains 5 analytical queries:

1. Fraud rate by transaction type (GROUP BY, aggregations)
2. Top fraudulent accounts (JOIN across 3 tables)
3. Transaction ranking by amount (window functions: RANK, AVG OVER)
4. Balance analysis of fraudulent transactions (CTE + CASE WHEN)
5. Fraud report stored procedure (parameterized)

## Key Findings

- Only **TRANSFER** and **CASH_OUT** transaction types contain fraud
- **TRANSFER** fraud rate: 0.77% with avg amount of 910,647
- **CASH_OUT** fraud rate: 0.18% with avg amount of 176,273
- 99% of fraud occurs through accounts with normal positive balance