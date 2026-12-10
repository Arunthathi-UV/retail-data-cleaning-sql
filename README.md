# Retail Data Cleaning and SQL Analysis

**Cleaning 541,910 raw transactions in SQL, measuring how cleaning changes the business numbers, and analysing revenue, products, countries and customer retention.**

**Tools:** SQLite (DB Browser for SQLite), SQL (joins, CASE, CTEs, window functions) | **Data:** UCI Online Retail II, 2010-2011 sheet

---

## Headline findings

> Fill in the final numbers here after the fixes marked [UPDATE] below. Keep this to three or four lines; it is the part most readers will see.

- Cleaning removed **150,760 of 541,910 rows (27.8%)** and changed reported revenue by **-10.4%** (£9.75M raw to £8.74M cleaned). [UPDATE if the revenue basis changes]
- Revenue is concentrated in **September to November 2011 (35.2% of cleaned revenue)**, with a peak of £1.14M in November 2011.
- The **UK generates 82.9%** of revenue; no other country exceeds about 3.3%.
- **Repeat customers (65.3%) generate 92.8% of revenue**, so converting first-time buyers is the main growth lever.

---

## 1. Business question

Retail transaction data is rarely analysis-ready. This project asks two questions:

1. **How dirty is the raw data, and how much do the cleaning decisions change the headline numbers?**
2. **Once cleaned, where does the revenue come from (time, product, country, customer type)?**

## 2. Data

- **Source:** UCI Machine Learning Repository, *Online Retail II* (UK online retailer, transactions for a gift-ware business). Link: [add the exact URL she used]
- **Scope used:** the 2010-2011 sheet only, covering **1 Dec 2010 to 9 Dec 2011** (541,910 data rows).
- **Fields:** Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer ID, Country.
- The raw data is **not included** in this repository. Please download it from the source above and check its licence terms.

## 3. Approach

1. Imported the CSV into SQLite as a **raw table that is never edited**.
2. **Profiled** the data (nulls, duplicates, negative values, formats) and logged every issue.
3. Wrote one **cleaning rule per issue**, applied in SQL into a new table, `retail_cleaned`.
4. Compared **raw vs cleaned** totals to see what each rule changed.
5. Ran the **business analysis** on the cleaned table only.

## 4. Data quality issues and cleaning rules

| # | Issue | Rows affected | Rule applied | Reason |
|---|-------|--------------:|--------------|--------|
| 1 | Header row imported as data | 1 | Removed; numeric fields cast | Import artefact |
| 2 | Dates stored as text (DD-MM-YYYY HH:MM) | 541,910 | Converted to ISO timestamp, added year-month | SQLite date functions need ISO format |
| 3 | Missing Customer ID | 135,080 | Excluded [UPDATE: or kept for revenue, excluded only from customer analysis] | Cannot be attributed to a customer |
| 4 | Cancelled invoices (prefix "C") | 9,288 | Excluded [UPDATE: also removed the original sale rows they reverse, see Section 8] | Reversals, not sales |
| 5 | Quantity <= 0 | 10,624 | Excluded (includes 1,336 stock adjustments with no "C" flag) | Returns / adjustments |
| 6 | Price <= 0 | 2,517 | Excluded | Not a valid sale |
| 7 | Non-product codes (POST, D, M, DOT, C2, BANK CHARGES, AMAZONFEE, S, CRUK, PADS, B) | 2,917 | Excluded | Postage, fees, discounts and manual entries |
| 8 | Exact duplicate rows | 5,268 | Removed (all 8 fields identical, first kept) | Likely double entries |

**Note:** the counts overlap (one row can break several rules), so they do not sum to the total rows removed.

## 5. Before vs after cleaning

| Stage | Rows | Revenue (£) | Customers | Invoices |
|-------|-----:|------------:|----------:|---------:|
| Raw | 541,910 | 9,747,766.00 | 4,372 | 25,900 |
| Cleaned | 391,150 | 8,737,227.64 | 4,334 | 18,402 |
| Change | -150,760 (-27.82%) | -1,010,538.36 (-10.37%) | -38 (-0.87%) | -7,498 (-28.95%) |

> [UPDATE] Add a **revenue bridge** here, showing how raw revenue becomes cleaned revenue step by step (raw, minus fees and postage, minus cancelled or invalid rows, minus rows without a Customer ID). It shows which rule drives the change, and keeps the claim honest, because removing sales without a Customer ID lowers revenue but is not "correcting an overstatement".

## 6. Business analysis (cleaned data)

**Revenue over time**
- Monthly revenue ran between £442K and £659K from December 2010 to August 2011.
- September 2011 rose 47.72% month on month to £938,752.63; November 2011 peaked at £1,136,534.00 across 2,642 orders.
- September to November made up £3.08M, or 35.22% of cleaned revenue.
- December 2011 covers only up to 9 December (£512,228.08), so its -54.93% change is a partial-month effect, not a real decline.

**Countries**
- United Kingdom: £7.24M (82.90%), 3,916 customers, 16,579 orders.
- Netherlands: £283,889.30 (3.25%), 9 customers. EIRE: £257,013.10 (2.94%), 3 customers.
- Small customer counts abroad mean a few large buyers drive those totals.

**Products**
- [UPDATE after checking StockCode 23843: it is the top product at £168,469.60 from a single order of 80,995 units. If a matching cancellation exists, exclude both rows and refresh this section.]
- Steady sellers: 22423 REGENCY CAKESTAND 3 TIER (£142,264.80, 1,703 orders) and 85123A WHITE HANGING HEART T-LIGHT HOLDER (£100,547.50, 1,978 orders).

**Customer retention**

| Customer type | Customers | Share | Revenue (£) | Revenue share | Avg per customer (£) |
|---------------|----------:|------:|------------:|--------------:|---------------------:|
| Repeat (2+ orders) | 2,829 | 65.27% | 8,110,622.00 | 92.83% | 2,866.96 |
| One-time | 1,505 | 34.73% | 626,605.90 | 7.17% | 416.35 |

## 7. Recommendations

1. **Plan stock and marketing for September to November**, which carries about a third of revenue.
2. **Focus on converting first-time buyers into repeat buyers.** A repeat customer is worth roughly seven times a one-time buyer in this data.
3. **Protect the UK base and treat overseas sales as opportunistic**, since a handful of customers drive them.
4. **Fix data capture at source**: missing Customer IDs, text-formatted dates and manual non-product codes caused most of the cleaning effort.

## 8. Limitations

- Rows without a Customer ID (135,080) are excluded, so revenue **understates total store sales** by omitting guest transactions.
- Cancellations and negative quantities are removed, so figures reflect **gross fulfilled sales, not net revenue after returns**. [UPDATE: mention how original sales that were later cancelled were handled.]
- "Repeat customer" means two or more orders **within this 12-month window only**; earlier purchases are not visible.
- Only the 2010-2011 sheet is used, so this is not a multi-year view.
- Exact duplicates were removed on the assumption they are double entries. Some may be genuine repeat lines.
- The analysis is **descriptive**. It shows what happened, not why, and makes no forecast.

## 9. Repository structure

```
sql/
  01_data_profiling.sql          schema checks, date validation, issue counts
  02_data_cleaning.sql           builds the retail_cleaned table
  03_before_after_comparison.sql raw vs cleaned KPIs
  04_business_analysis.sql       monthly revenue, products, countries, retention, MoM growth
outputs/
  *.csv                          exported query results (e.g. 02_before_after_comparison.csv)
README.md
```

## 10. How to reproduce

1. Download *Online Retail II* from the source above and save the 2010-2011 sheet as CSV (UTF-8).
2. Open **DB Browser for SQLite**, create a new database, and import the CSV with **"Column names in first line" ticked**. Name the table `raw_2010_2011`.
3. Open **Execute SQL** and run the scripts in `sql/` in numeric order (01 to 04). Press **Ctrl+S** after the cleaning script.
4. Compare your outputs with the CSV files in `outputs/`.

## 11. Skills demonstrated

Data profiling and validation, rule-based cleaning, handling text dates, deduplication, KPI comparison, CTEs, window functions (running totals, ranking, month-on-month change), and communicating findings with their limits.

---

*Author: Arunthathi U V | [LinkedIn link] | Data: UCI Online Retail II*
