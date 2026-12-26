# Bluestock Mutual Fund Analytics
# Data Dictionary

## 1. Database Overview

**Project:** Mutual Fund Analytics Platform  
**Organization:** Bluestock Fintech  
**Database:** bluestock_mf.db  
**Database Type:** SQLite  
**Schema Design:** Star Schema  
**Total Tables:** 6  
**Total Columns:** 64  

This document describes the database tables, columns, data types, constraints, business meanings, and source datasets used in the Bluestock Mutual Fund Analytics Platform.

---

## 2. Table: dim_fund

**Description:** Stores mutual fund scheme master information, including fund house, scheme category, investment plan, expense ratio, fund manager, and risk classification.

**Source Dataset:** `fund_master_cleaned.csv`

| Column Name | Data Type | Key / Constraint | Description |
|---|---|---|---|
| fund_key | INTEGER | PK, AUTOINCREMENT | Unique identifier assigned to each mutual fund scheme. |
| amfi_code | INTEGER | UNIQUE, NOT NULL | AMFI identification code of the mutual fund scheme. |
| fund_house | TEXT | | Name of the mutual fund company or asset management company. |
| scheme_name | TEXT | | Name of the mutual fund scheme. |
| category | TEXT | | Main investment category of the scheme. |
| sub_category | TEXT | | Specific sub-category of the mutual fund scheme. |
| plan | TEXT | | Investment plan, such as Direct or Regular. |
| launch_date | TEXT | | Date on which the mutual fund scheme was launched. |
| benchmark | TEXT | | Benchmark index used to compare scheme performance. |
| expense_ratio_pct | REAL | | Annual expense ratio charged by the mutual fund, expressed as a percentage. |
| exit_load_pct | REAL | | Exit load charged on eligible withdrawals, expressed as a percentage. |
| min_sip_amount | INTEGER | | Minimum amount required to start a SIP investment, in INR. |
| min_lumpsum_amount | INTEGER | | Minimum amount required for a lump-sum investment, in INR. |
| fund_manager | TEXT | | Name of the fund manager managing the scheme. |
| risk_category | TEXT | | Risk classification of the mutual fund scheme. |
| sebi_category_code | TEXT | | SEBI classification code associated with the scheme. |

**Primary Key:** `fund_key`  
**Foreign Keys:** None

**Additional Constraints:**
- `fund_key` uses AUTOINCREMENT.
- `amfi_code` must be unique and cannot be NULL.

---

## 3. Table: dim_date

**Description:** Stores calendar and date-related information used for time-based analysis and joining with fact tables.

**Source:** Derived calendar information from the date values used in the cleaned datasets.

| Column Name | Data Type | Key / Constraint | Description |
|---|---|---|---|
| date_key | INTEGER | PK | Unique identifier for each calendar date. |
| full_date | TEXT | UNIQUE, NOT NULL | Complete calendar date stored as text. |
| year | INTEGER | | Calendar year associated with the date. |
| month | INTEGER | | Numeric month value, ranging from 1 to 12. |
| month_name | TEXT | | Name of the calendar month. |
| quarter | INTEGER | | Calendar quarter associated with the date. |
| day | INTEGER | | Day of the month. |
| day_name | TEXT | | Name of the weekday. |

**Primary Key:** `date_key`  
**Foreign Keys:** None

**Additional Constraints:**
- `full_date` must be unique and cannot be NULL.

---

## 4. Table: fact_nav

**Description:** Stores historical Net Asset Value (NAV) records for mutual fund schemes across different dates.

**Source Dataset:** `nav_history_cleaned.csv`

| Column Name | Data Type | Key / Constraint | Description |
|---|---|---|---|
| nav_key | INTEGER | PK, AUTOINCREMENT | Unique identifier for each NAV record. |
| fund_key | INTEGER | FK, NOT NULL | References the mutual fund scheme in dim_fund. |
| date_key | INTEGER | FK, NOT NULL | References the calendar date in dim_date. |
| nav | REAL | NOT NULL, CHECK | Net Asset Value of the mutual fund scheme on the recorded date. |

**Primary Key:** `nav_key`

**Foreign Keys:**
- `fund_key` references `dim_fund(fund_key)`.
- `date_key` references `dim_date(date_key)`.

**Additional Constraints:**
- NAV must be greater than zero.
- Combination of `fund_key` and `date_key` must be unique.

---

## 5. Table: fact_transactions

**Description:** Stores investor transaction information, including transaction type, investment amount, geographical details, investor demographics, and payment information.

**Source Dataset:** `investor_transactions_cleaned.csv`

| Column Name | Data Type | Key / Constraint | Description |
|---|---|---|---|
| transaction_key | INTEGER | PK, AUTOINCREMENT | Unique identifier for each investor transaction. |
| fund_key | INTEGER | FK, NOT NULL | References the mutual fund scheme in dim_fund. |
| date_key | INTEGER | FK, NOT NULL | References the transaction date in dim_date. |
| investor_id | TEXT | | Identifier associated with the investor. |
| transaction_type | TEXT | NOT NULL, CHECK | Type of transaction: SIP, Lumpsum, or Redemption. |
| amount_inr | INTEGER | NOT NULL, CHECK | Transaction amount expressed in Indian Rupees. |
| state | TEXT | | State associated with the investor's location. |
| city | TEXT | | City associated with the investor's location. |
| city_tier | TEXT | | Classification of the city based on its tier. |
| age_group | TEXT | | Age-group classification of the investor. |
| gender | TEXT | | Gender information recorded for the investor. |
| annual_income_lakh | REAL | | Annual income of the investor expressed in lakh rupees. |
| payment_mode | TEXT | | Payment method used for the transaction. |
| kyc_status | TEXT | | Know Your Customer verification status of the investor. |

**Primary Key:** `transaction_key`

**Foreign Keys:**
- `fund_key` references `dim_fund(fund_key)`.
- `date_key` references `dim_date(date_key)`.

**Additional Constraints:**
- Transaction type must be one of: `SIP`, `Lumpsum`, `Redemption`.
- Transaction amount must be greater than zero.

---

## 6. Table: fact_performance

**Description:** Stores mutual fund scheme performance indicators, including historical returns, benchmark returns, risk measures, expense ratios, and ratings.

**Source Dataset:** `scheme_performance_cleaned.csv`

| Column Name | Data Type | Key / Constraint | Description |
|---|---|---|---|
| performance_key | INTEGER | PK, AUTOINCREMENT | Unique identifier for each performance record. |
| fund_key | INTEGER | FK, NOT NULL, UNIQUE | References the mutual fund scheme in dim_fund. |
| return_1yr_pct | REAL | | Mutual fund return over one year, expressed as a percentage. |
| return_3yr_pct | REAL | | Mutual fund return over three years, expressed as a percentage. |
| return_5yr_pct | REAL | | Mutual fund return over five years, expressed as a percentage. |
| benchmark_3yr_pct | REAL | | Benchmark return over three years, expressed as a percentage. |
| alpha | REAL | | Measure of the fund's excess return relative to its benchmark or risk-adjusted expectation. |
| beta | REAL | | Measure of the fund's sensitivity to market movements. |
| sharpe_ratio | REAL | | Risk-adjusted return measured using the Sharpe ratio. |
| sortino_ratio | REAL | | Risk-adjusted return measured using downside volatility. |
| std_dev_ann_pct | REAL | | Annualized standard deviation measuring return volatility. |
| max_drawdown_pct | REAL | | Maximum observed peak-to-trough decline, expressed as a percentage. |
| aum_crore | REAL | | Assets Under Management expressed in crore rupees. |
| expense_ratio_pct | REAL | | Annual expense ratio of the scheme, expressed as a percentage. |
| morningstar_rating | INTEGER | | Morningstar rating assigned to the mutual fund scheme. |
| risk_grade | TEXT | | Risk grade or classification of the scheme. |

**Primary Key:** `performance_key`

**Foreign Key:**
- `fund_key` references `dim_fund(fund_key)`.

**Additional Constraints:**
- `fund_key` must be unique, allowing only one performance record per fund.

---

## 7. Table: fact_aum

**Description:** Stores Assets Under Management (AUM) information by fund house and reporting date.

**Source Dataset:** `aum_by_fund_house_cleaned.csv`

| Column Name | Data Type | Key / Constraint | Description |
|---|---|---|---|
| aum_key | INTEGER | PK, AUTOINCREMENT | Unique identifier for each AUM record. |
| date_key | INTEGER | FK, NOT NULL | References the reporting date in dim_date. |
| fund_house | TEXT | NOT NULL | Name of the mutual fund company or asset management company. |
| aum_lakh_crore | REAL | | Assets Under Management expressed in lakh crore rupees. |
| aum_crore | INTEGER | | Assets Under Management expressed in crore rupees. |
| num_schemes | INTEGER | | Number of mutual fund schemes managed by the fund house. |

**Primary Key:** `aum_key`

**Foreign Key:**
- `date_key` references `dim_date(date_key)`.

**Additional Constraints:**
- Combination of `date_key` and `fund_house` must be unique.
- `date_key` and `fund_house` cannot be NULL.

---

## 8. Primary Key and Foreign Key Relationships

The database follows a star schema structure consisting of two dimension tables and four fact tables.

| Fact Table | Foreign Key | Referenced Table | Referenced Column |
|---|---|---|---|
| fact_nav | fund_key | dim_fund | fund_key |
| fact_nav | date_key | dim_date | date_key |
| fact_transactions | fund_key | dim_fund | fund_key |
| fact_transactions | date_key | dim_date | date_key |
| fact_performance | fund_key | dim_fund | fund_key |
| fact_aum | date_key | dim_date | date_key |

### Relationship Summary

- `dim_fund` connects mutual fund information with NAV, transaction, and performance records.
- `dim_date` connects calendar information with NAV, transaction, and AUM records.
- The fact tables store measurable business information for analytical reporting.

---

## 9. Source Data References

The database was developed using the following cleaned datasets:

| Source File | Database Table |
|---|---|
| fund_master_cleaned.csv | dim_fund |
| nav_history_cleaned.csv | fact_nav |
| investor_transactions_cleaned.csv | fact_transactions |
| scheme_performance_cleaned.csv | fact_performance |
| aum_by_fund_house_cleaned.csv | fact_aum |
| Date values from the cleaned datasets | dim_date |
| data_quality_summary.csv | Supporting data quality documentation |

**Original Data Sources:**
- Association of Mutual Funds in India (AMFI).
- MFAPI.in for mutual fund NAV information.
- Cleaned datasets generated during Task 2 data processing.

---

## 10. Conclusion

The Bluestock Mutual Fund Analytics database contains six tables with 64 columns, including two dimension tables and four fact tables.

The database uses primary keys, foreign keys, unique constraints, and check constraints to maintain data integrity and support reliable analytical queries.

This data dictionary provides a reference for understanding the database structure, column definitions, relationships, business meanings, and source datasets used in the Mutual Fund Analytics Platform.

**Deliverable:** `data_dictionary.md`  
**Project:** Bluestock Fintech Mutual Fund Analytics  
**Task:** Task 2 – Requirement 7