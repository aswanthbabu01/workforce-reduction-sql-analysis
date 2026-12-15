# Tech Workforce Reduction Analysis (MySQL)

This project cleans and analyses a global tech workforce reduction dataset (`2020-2023`) end-to-end in **MySQL 8.0+**. Starting from `2,361` raw rows, I built non-destructive staging tables to remove duplicates, standardise inconsistent text and date formats, fill in missing industries where possible, and run exploratory queries across companies, countries, industries, funding stages, and rolling monthly totals.

## Key Findings from EDA ([`sql/exploratory_data_analysis.sql`](sql/exploratory_data_analysis.sql))

* **Overall Scale:** **383,659** total layoffs across `1,995` cleaned events (`2020-03-11` to `2023-03-06`), with **116** companies laying off 100% of their staff (complete shutdowns) and a peak single-event layoff of **12,000** (`Google`).
* **Early-2023 Surge (Partial Year):** Layoffs jumped from **80,998** in 2020 and **15,823** in 2021 to **160,661** in 2022, followed by **125,677** in just the first two months of 2023 (through March 6, 2023). **January 2023** was the single highest month at **84,714** layoffs, ahead of **November 2022 (`53,451`)** and **February 2023 (`36,493`)**.
* **Top Companies:** **Amazon (`18,150`)**, **Google (`12,000`)**, **Meta (`11,000`)**, **Salesforce (`10,090`)**, and **Microsoft (`10,000`)**.
* **Top Countries:** **United States (`256,559`)**, **India (`35,993`)**, **Netherlands (`17,220`)**, **Sweden (`11,264`)**, and **Brazil (`10,391`)**.
* **Top Industries & Funding Stage:** **Consumer (`45,182`)** and **Retail (`43,613`)** saw the largest cuts, followed by **Transportation (`33,748`)** and **Finance (`28,344`)**. By stage, **Post-IPO** companies accounted for **204,132** layoffs (more than half of the dataset).

## Key Analytical Takeaways & Recommendations

1. **Track Monthly Layoff Velocity Instead of Raw Annual Totals:** Because 2023 data stops on March 6, comparing annual sums directly understates the early-2023 wave. Monthly rolling totals show that 9 weeks of 2023 already reached 78% of all 2022 layoffs.
2. **Separate Post-IPO Restructurings from Startup Shutdowns:** Raw headcount totals are dominated by mega-cap Post-IPO firms (204,132 layoffs), while 116 smaller companies shut down completely (`percentage_laid_off = 1`). Reporting both views together avoids hiding early-stage failure risk.
3. **Add Total Headcount in Future Tracking:** Capturing company headcount (or deriving estimated pre-layoff headcount via `total_laid_off / percentage_laid_off` where both exist) makes cross-company comparisons much fairer than raw layoff counts alone.

## Data Cleaning Audit (`2,361` -> `1,995` Rows)

All cleaning steps live in [`sql/data_cleaning.sql`](sql/data_cleaning.sql) and run against staging copies (`layoffs_staging` -> `layoffs_staging2`) so the raw `layoffs` table stays untouched:

| Cleaning Step | What Was Done | Impact |
| :--- | :--- | :--- |
| **Deduplication** | Used `ROW_NUMBER() OVER (PARTITION BY ...)` across all 9 columns and deleted rows where `row_num > 1` | Removed **5** exact duplicate rows (`2,361` -> `2,356`) |
| **Standardising Text & Dates** | Trimmed company names, merged `Crypto%` variants into `Crypto`, stripped the trailing `.` from `United States.`, and converted `MM/DD/YYYY` strings to native `DATE` via `STR_TO_DATE` | Clean date range: `2020-03-11` to `2023-03-06` |
| **Blank & Null Handling** | Converted blank `industry` strings to `NULL`, filled missing industries via a self-join on `company` + `location`, and removed rows where both `total_laid_off` and `percentage_laid_off` were `NULL` | Removed **361** unusable rows (`2,356` -> **`1,995`**) |
| **Cleanup** | Dropped the helper `row_num` column and ran a final row, date, and sum check | Ready for EDA (`383,659` total layoffs) |

**Two edge-case NULLs intentionally kept:**
* `Bally's Interactive` still has `industry = NULL` because there is no second row for it to self-join from.
* `Blackbaud` (`500` layoffs) has `date = NULL` and is excluded from yearly and monthly trend queries via `WHERE date IS NOT NULL`.

## SQL Concepts Used

* **CTEs & Window Functions:** `ROW_NUMBER()` for deduplication, `DENSE_RANK() OVER (PARTITION BY years ORDER BY total_laid_off DESC)` for top-3 companies per year, and `SUM() OVER (ORDER BY dates ASC)` for cumulative monthly rolling totals.
* **Data Cleaning in MySQL:** Staging tables (`CREATE TABLE ... LIKE`), `STR_TO_DATE` + `ALTER TABLE MODIFY COLUMN`, `TRIM(TRAILING '.' FROM ...)`, and self-join `UPDATE` for null imputation.

## Repository Structure

```text
workforce-reduction-sql-analysis/
├── data/
│   ├── layoffs.csv                      # Raw dataset (2,361 rows)
│   └── layoffs_staging2.csv             # Cleaned dataset (1,995 rows)
├── sql/
│   ├── data_cleaning.sql                # Re-runnable MySQL cleaning pipeline
│   └── exploratory_data_analysis.sql    # EDA queries (totals, rankings, rolling sum)
├── .gitignore
└── README.md
```

## How to Run Locally

1. Create a schema named `world_layoffs` in MySQL 8.0+ and import `data/layoffs.csv` as the `layoffs` table.
2. Run `sql/data_cleaning.sql` to build and clean `layoffs_staging2` (if Safe Update Mode is turned on in MySQL Workbench, run `SET SQL_SAFE_UPDATES = 0;` first).
3. Run `sql/exploratory_data_analysis.sql` against `layoffs_staging2` to reproduce all findings.
