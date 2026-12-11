# Power BI dashboard: build guide

Power BI files (.pbix) can only be made in Power BI Desktop, so this guide walks you through building the dashboard yourself. It takes about 1–2 hours the first time. Power BI Desktop is free from the Microsoft Store (Windows only).

## 1. Load and clean the data

1. Open Power BI Desktop and go to **Home > Transform data** to open Power Query.
2. Click **New Source > Blank Query**, then **Advanced Editor**.
3. Paste the contents of `power_query_clean_sales.m` and change `FilePath` to where `superstore_sales_raw.csv` is saved.
4. Rename the query to **Sales**, then click **Close & Apply**.

You should now have one table, **Sales**, with 8,399 rows and the validation columns (Pricing Check, Duplicate Check, Data Quality Status, and so on).

## 2. Add a date table

**Modeling > New table**, then paste:

```DAX
Calendar =
ADDCOLUMNS (
    CALENDAR ( DATE ( 2009, 1, 1 ), DATE ( 2012, 12, 31 ) ),
    "Year", YEAR ( [Date] ),
    "Month", FORMAT ( [Date], "MMM" ),
    "Month No", MONTH ( [Date] ),
    "Year-Month", FORMAT ( [Date], "YYYY-MM" )
)
```

In **Model view**, drag `Calendar[Date]` onto `Sales[Order Date]` to create the relationship. Select the Month column and use **Sort by column > Month No**.

## 3. Create the measures

Select the Sales table, then **Modeling > New measure** for each:

```DAX
Total Sales = SUM ( Sales[Sales] )

Total Profit = SUM ( Sales[Profit] )

Profit Margin = DIVIDE ( [Total Profit], [Total Sales] )

Order Lines = COUNTROWS ( Sales )

Orders = DISTINCTCOUNT ( Sales[Order ID] )

Avg Sale per Line = DIVIDE ( [Total Sales], [Order Lines] )

Loss-Making Lines = CALCULATE ( [Order Lines], Sales[Profit] < 0 )

Exception Lines = CALCULATE ( [Order Lines], Sales[Data Quality Status] = "Exception" )

Exception Rate = DIVIDE ( [Exception Lines], [Order Lines] )

Sales at Risk = CALCULATE ( [Total Sales], Sales[Data Quality Status] = "Exception" )

Sales LY = CALCULATE ( [Total Sales], SAMEPERIODLASTYEAR ( Calendar[Date] ) )

Sales YoY % = DIVIDE ( [Total Sales] - [Sales LY], [Sales LY] )
```

Format Total Sales and Total Profit as currency with no decimals, and Profit Margin, Exception Rate and Sales YoY % as percentages.

## 4. Build the report pages

**Page 1: Sales Overview**
- 4 **Card** visuals: Total Sales, Total Profit, Profit Margin, Orders.
- **Line chart**: Calendar[Year-Month] on the X-axis, Total Sales and Total Profit as values.
- **Clustered bar chart**: Region on the Y-axis, Total Sales as the value, sorted descending.
- **Donut chart**: Product Category with Total Sales.
- **Slicers**: Calendar[Year], Customer Segment, Region.

**Page 2: Profitability**
- **Matrix**: Product Category > Product Sub-Category as rows; Total Sales, Total Profit and Profit Margin as values. Add conditional formatting (background colour) on Profit Margin.
- **Scatter chart**: Discount on the X-axis, Profit on the Y-axis, Product Sub-Category in Legend. This shows that higher discounts mean lower profit.
- **Table**: Top 10 products. Use Product Name with Total Sales and Total Profit, then a Top N filter of 10 by Total Sales.

**Page 3: Data Quality**
- **Cards**: Exception Lines, Exception Rate, Sales at Risk.
- **Bar chart**: count of lines by exception type. Add the 4 check columns as separate bars, or unpivot them in Power Query.
- **Table**: the exception lines, with a visual-level filter Data Quality Status = "Exception". Show Row ID, Order ID, Product Name, Sales, Expected Sales, Variance % and the 4 check columns.

## 5. Finish and publish

1. Use a consistent theme: **View > Themes**.
2. Give every page a title text box.
3. Save as `PoS_Sales_Dashboard.pbix`.
4. Optional, but strong for your resume: sign in with a free Microsoft account, click **Publish**, then in the Power BI service use **File > Embed report > Publish to web** to get a public link. Note: publishing to the web needs a work or school account, and some organisations disable it. If that isn't available, take screenshots of each page for the GitHub README instead.

## What to say in an interview

- **Why keep exception lines instead of deleting them?** So totals still reconcile to the raw extract, and every issue is visible and can be followed up.
- **Why a separate Calendar table?** Time-intelligence functions like SAMEPERIODLASTYEAR need a continuous date table.
- **Biggest finding:** Furniture brings in about 35% of sales but earns only about 2.3% margin, and lines discounted 10% or more earn about half the margin of lines under 5%.
