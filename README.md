# Retail Point-of-Sale Sales Analysis Dashboard

End-to-end point-of-sale (PoS) data workflow: **collect → validate → clean and condition → log exceptions → reconcile → report**, built in **MS Excel, Power Query and Power BI**.

## Dataset

- **Superstore Sales**, the public Tableau sample dataset of Canadian retail orders from 2009–2012.
- **8,399 order lines** · 795 customers · 1,263 products · 8 regions · 3 product categories.
- Source copy: [github.com/curran/data](https://github.com/curran/data/tree/gh-pages/superstoreSales)

## What's in this repo

| File | What it is |
|---|---|
| `superstore_sales_raw.csv` | Raw extract, exactly as received |
| `PoS_Sales_Analysis.xlsx` | Main workbook: cleaning, validation, exception log, reconciliation, summary and dashboard |
| `power_query_clean_sales.m` | Power Query script that repeats the cleaning and validation automatically |
| `PowerBI/PoS_Sales_Dashboard.pbix` | Power BI dashboard: 3 pages, 16 DAX measures, Calendar table |
| `PowerBI/PoS_Sales_Dashboard.pbip` (+ folders) | The same dashboard as a Power BI Project (text files, easy to version in Git) |
| `POWER_BI_GUIDE.md` | How the data model, DAX measures and pages are built |
| `screenshots/` | Dashboard screenshots |

## Power BI dashboard

**Sales Overview:** KPI cards, monthly trend, category mix, sales by region, year and segment slicers
![Sales Overview](screenshots/powerbi_sales_overview.jpg)

**Profitability:** category and sub-category margin matrix, sales vs margin scatter, segment and region comparison
![Profitability](screenshots/powerbi_profitability.jpg)

**Data Quality:** exception KPIs, exceptions by type, and a follow-up list of every exception line
![Data Quality](screenshots/powerbi_data_quality.jpg)

## Workbook walkthrough

| Sheet | Purpose |
|---|---|
| **Dashboard** | 6 charts: region, year, category, segment, discount band and data-quality exceptions |
| **Summary** | Reconciliation, data-quality counts, KPIs and performance tables, all built with formulas (SUMIFS, COUNTIFS, INDEX/MATCH, LARGE) |
| **Settings** | Validation thresholds you can change: pricing tolerance 20%, shipment delay 30 days |
| **Raw_Data** | Untouched source data |
| **Cleaning_Log** | Every standardization change and how many rows it affected |
| **Clean_Data** | Conditioned data plus 12 formula columns that validate every line; exception rows are highlighted |
| **Exception_Log** | One row per exception: type, detail, likely cause, owner, status (dropdown) and resolution |
| **Product_Sales** | Sales and profit per product, used for the Top 10 table |

## Validation rules

| Check | Rule | Lines flagged |
|---|---|---|
| Pricing variance | Actual sales differ from *Qty × Unit Price × (1 − Discount) + Shipping* by more than 20% | 89 |
| Possible duplicate | Same product appears more than once on the same order | 4 |
| Delayed shipment | Shipped more than 30 days after the order date | 3 |
| Missing base margin | Product Base Margin is blank | 63 |
| **Total exception lines** | | **159 (1.9% of lines, $299K in sales)** |
| Data gap (reported separately) | Order Priority = "Not Specified" | 1,672 (19.9%) |

Cleaning also corrected **2,619 misspelled values** ("Saskachewan" → Saskatchewan, "Prarie" → Prairie), trimmed text, and converted text dates to real dates. **No rows were deleted**, so every total reconciles exactly to the raw extract: 8,399 lines, $14.92M sales, $1.52M profit, 214,777 units.

## Key findings

- **Total sales $14.92M, profit $1.52M, margin 10.2%.**
- **Technology** is the largest category: 40.1% of sales at a 14.8% margin.
- **Furniture** brings in 34.7% of sales but earns only a **2.3% margin**, making it the main profitability problem.
- **Discounts erode profit:** lines discounted 10% or more earn a 6.4% margin, against 12.4% for lines under 5%.
- **4,264 order lines (50.8%) lost money**, with losses totalling $1.10M.
- **West** is the biggest region (24.1% of sales). **Nunavut** has the weakest margin at 2.4%.
- 3 of the top 10 products by sales are loss-making, including a videoconferencing unit and a copier.

## How to run

1. Open `PoS_Sales_Analysis.xlsx` and start at **Dashboard** and **Summary**.
2. Change a threshold in **Settings** and every check, count and chart updates.
3. Power BI: open `PowerBI/PoS_Sales_Dashboard.pbix` in Power BI Desktop (free). If the CSV is in a different folder on your computer, update `FilePath` in Transform data > Advanced Editor, then click Refresh.

## Skills demonstrated

Data collection · data validation and quality checks · data cleaning and conditioning · exception logging and root-cause analysis · reconciliation · Excel (SUMIFS, COUNTIFS, INDEX/MATCH, conditional formatting, data validation, charts) · Power Query · Power BI and DAX
