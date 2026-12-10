# Retail Data Cleaning & SQL Revenue Analysis (2010–2011)

## 1. Business Question
Raw transactional retail exports often contain cancelled orders, unattributed guest checkouts, non-product accounting entries, duplicate lines, and text-formatted dates. 
This project builds a reproducible **SQL data-validation and cleaning pipeline** in SQLite, quantifies **how cleaning changes core business KPIs (Before vs. After)**, and answers key revenue questions across **months, products, countries, and customer retention**.

---

## 2. Data Source & Tools
* **Dataset:** [UCI Online Retail II Dataset](https://archive.ics.uci.edu/dataset/502/online+retail+ii) — `Year 2010-2011` sheet (`541,910` raw transaction rows).
* **Tooling:** SQLite / DB Browser for SQLite.
* **Approach:** The raw imported table (`"Copy of online_retail_II"`) was preserved untouched; all validation and cleaning rules were applied in SQL to create `retail_cleaned`.

---

## 3. Data Quality Issues Log & Cleaning Rules

| # | Issue Identified | Business / Technical Risk | Cleaning Rule Applied | Raw Rows Affected |
|---|---|---|---|---|
| 1 | **Embedded header row (`field1 = 'Invoice'`)** | Imported header row as data; forced all columns to `TEXT` | Excluded `field1 = 'Invoice'`; renamed columns & `CAST` numeric fields (`quantity`, `unit_price`) | 1 |
| 2 | **Dates stored as `DD-MM-YYYY HH:MM` text** | Breaks chronological sorting and monthly aggregation | Parsed into ISO `YYYY-MM-DD HH:MM` (`invoice_timestamp`) and `YYYY-MM` (`invoice_month`) | 541,910 |
| 3 | **Missing `Customer ID`** | Cannot measure repeat vs. one-time buyers | Excluded rows where `Customer ID` is NULL or blank | 135,080 |
| 4 | **Cancelled invoices (`C%`)** | Distorts gross order volume and creates negative revenue lines | Excluded `Invoice LIKE 'C%'` | 9,288 |
| 5 | **Non-positive `Quantity` (`<= 0`)** | Includes returns plus 1,336 unflagged stock adjustments without a `C` prefix | Excluded `Quantity <= 0` | 10,624 |
| 6 | **Zero or negative `Price` (`<= 0`)** | Free/damaged/adjustment rows skew pricing metrics | Excluded `Price <= 0` | 2,517 |
| 7 | **Non-product `StockCode`s** | Postage, discounts, bank charges, and manual fees inflate product rankings | Excluded `POST`, `D`, `M`, `DOT`, `C2`, `BANK CHARGES`, `AMAZONFEE`, `S`, `CRUK`, `PADS`, `B` | 2,917 |
| 8 | **Exact duplicate rows** | Double-counts identical line items and inflates revenue | Deduplicated via `ROW_NUMBER()` across all 8 raw fields, keeping first occurrence | 5,268 |

*Note: Individual issue counts are evaluated independently against the raw table and overlap (e.g., cancelled invoices also carry negative quantities), so they do not sum linearly.*

---

## 4. Before-and-After Comparison (Raw vs. Cleaned)

| Dataset Stage | Total Rows | Total Revenue (£) | Distinct Customers | Distinct Invoices |
|---|---:|---:|---:|---:|
| **Raw Data (excl. header)** | 541,910 | £9,747,766.00 | 4,372 | 25,900 |
| **Cleaned Data (`retail_cleaned`)** | 391,150 | £8,737,227.64 | 4,334 | 18,402 |
| **Net Change** | **-150,760 (-27.82%)** | **-£1,010,538.36 (-10.37%)** | **-38 (-0.87%)** | **-7,498 (-28.95%)** |

*(Script: [`sql/03_before_after_comparison.sql`](sql/03_before_after_comparison.sql) | Output: [`outputs/02_before_after_comparison.csv`](outputs/02_before_after_comparison.csv))*

**Why Cleaning Matters:**
* Nearly **28% of raw rows** and **29% of raw invoices** were excluded due to missing Customer IDs, cancellations, duplicates, zero-price entries, and non-product accounting codes.
* Uncleaned raw revenue overstated customer-attributed fulfilled product revenue by **£1.01M (+10.37%)**, largely driven by unattributed guest/dotcom transactions and postage/fee codes (`DOT` alone accounted for £206.2K in raw rows).

---

## 5. Key Business Findings

### 1. Strong Q4 Surge: Sep–Nov Generated 35.2% of Annual Revenue
* Revenue remained steady between **£442K and £659K** per month from December 2010 through August 2011, then surged **+47.72% MoM in September 2011** (£938,752.63) and peaked in **November 2011 at £1,136,534.00** across 2,642 orders.
* Together, **September–November 2011** generated **£3.08M (35.22% of total cleaned revenue)**, showing heavy pre-holiday wholesale restocking. *(Note: December 2011 is a partial month ending Dec 9, 2011.)*

### 2. Core Revenue Is Heavily UK-Driven, While Top International Accounts Are High-Volume Wholesale Buyers
* The **United Kingdom** generated **£7.24M (82.90%)** of cleaned revenue across 3,916 customers and 16,579 orders.
* Export markets showed concentrated B2B/wholesale buying: **Netherlands** ranked #2 (**£283,889.30**, 3.25%) from just **9 customers** (~£31.5K per customer), and **EIRE** ranked #3 (**£257,013.10**, 2.94%) from only **3 customers**.
* At the product level, **StockCode `23843`** ranked #1 by total revenue (**£168,469.60**) from a **single bulk order of 80,995 units**, whereas core everyday staples like **`22423` (`REGENCY CAKESTAND 3 TIER`, £142,264.80 across 1,703 orders)** and **`85123A` (`WHITE HANGING HEART T-LIGHT HOLDER`, £100,547.50 across 1,978 orders)** drove consistent recurring demand.

### 3. Repeat Customers Drive 92.8% of All Revenue
* **2,829 repeat customers (65.27% of the customer base)** generated **£8,110,622.00 (92.83% of total revenue)**—averaging **£2,866.96 per customer**.
* In contrast, **1,505 one-time buyers (34.73% of customers)** contributed only **£626,605.90 (7.17% of revenue)**—averaging **£416.35 per customer** (nearly **7x lower** than repeat customers). Retaining and converting first-time buyers into second-order accounts is the highest-leverage growth driver.

---

## 6. Limitations
* **Excluded Missing Customer IDs:** Removing `135,080` rows without a `Customer ID` ensures accurate customer-level retention metrics, but understates total storewide revenue by excluding anonymous/guest transactions.
* **Gross Fulfilled Sales vs. Net Revenue:** Removing cancelled invoices (`C%`) and negative quantities isolates fulfilled demand; calculating true net revenue after returns would require linking credit notes back to original invoices.
* **Partial Final Month:** December 2011 contains transactions only through December 9, 2011 (`£512,228.08`), so MoM comparisons for `2011-12` (`-54.93%`) reflect an incomplete month rather than an actual drop in demand.

---

## Repository Structure
* [`sql/01_data_profiling.sql`](sql/01_data_profiling.sql) — Raw schema checks, date format validation, and Issues Log counts.
* [`sql/02_data_cleaning.sql`](sql/02_data_cleaning.sql) — Builds `retail_cleaned` with standardized ISO dates, numeric casting, and deduplication.
* [`sql/03_before_after_comparison.sql`](sql/03_before_after_comparison.sql) — Raw vs. cleaned KPI validation comparison.
* [`sql/04_business_analysis.sql`](sql/04_business_analysis.sql) — Monthly revenue, top products, country breakdown, customer retention, and window-function MoM growth.
* [`outputs/`](outputs/) — Exported CSV results for every validation and analysis step.
