<div align="center">

# DataCo Supply Chain Analysis

**From raw CSV to an interactive Power BI dashboard: SQL Server cleaning, a DAX data model, and four pages of business insight.**


![SQL Server](https://img.shields.io/badge/SQL%20Server-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)


![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)


![DAX](https://img.shields.io/badge/DAX-2B2B2B?style=for-the-badge)


![Status](https://img.shields.io/badge/Status-Complete-2E7D32?style=for-the-badge)


</div>


## Contents

- [Project overview](#project-overview)
- [Key results](#key-results)
- [Dashboard preview](#dashboard-preview)
- [Business questions](#business-questions)
- [Key findings](#key-findings)
- [Data](#data)
- [Data cleaning in SQL Server](#data-cleaning-in-sql-server)
- [Data model and DAX measures](#data-model-and-dax-measures)
- [Recommendations](#recommendations)
- [Limitations](#limitations)
- [Repository structure](#repository-structure)
- [How to use this project](#how-to-use-this-project)
- [Author](#author)


## Project overview

DataCo is an online retailer of sports and outdoor goods. This project takes its raw order records, cleans them with SQL, and turns them into a four-page Power BI report that answers twelve business questions about **sales, profit, delivery performance and customers**.

The work follows a complete analytics workflow:

1. Import the raw file into SQL Server and keep an untouched backup.
2. Clean a working copy with SQL, and document every step.
3. Load the clean table into Power BI, build a date table, a relationship and DAX measures.
4. Design four dashboard pages, each built around clear business questions.
5. Check the dashboard totals against SQL, then write up the results.


## Key results

| Measure | Value |
|---|---|
| Total sales | **36.78M** |
| Total profit | **3.97M** (10.78% margin) |
| Orders / customers | 65,752 orders from 20,652 customers |
| Order items flagged as late | **54.83%** |
| Late rate on First Class shipping | **95.3%** |
| Orders containing at least one loss-making item | 24,649 (37%) |
| Orders stuck before completion | 27,519 (42%) |


## Dashboard preview

> Screenshots are stored in the `screenshots` folder.

### 1. Executive Summary


![Executive Summary](screenshots/01-executive-summary.png)



### 2. Sales and Profit


![Sales and Profit](screenshots/02-sales-and-profit.png)



### 3. Delivery Performance


![Delivery Performance](screenshots/03-delivery-performance.png)



### 4. Markets and Orders


![Markets and Orders](screenshots/04-markets-and-orders.png)



Every page has dropdown slicers for **Year**, **Market** and **Department**, so any chart can be filtered the same way.


## Business questions

| Page | Question |
|---|---|
| **Executive Summary** | Is the business healthy overall? |
| **Sales and Profit** | Which departments make the most profit? |
| | Which customer segment earns the most profit per order? |
| | How much profit do loss-making items cost? |
| **Delivery Performance** | What share of deliveries is late? |
| | Which shipping mode is most often late? |
| | Which markets have the most late deliveries? |
| **Markets and Orders** | Which markets and countries sell the most? |
| | Which customers and regions give the most repeat orders? |
| | How many orders are stuck in pending, on hold or fraud review? |


## Key findings

**Sales and profit**
- Sales and profit were steady from 2015 to 2017, with a profit margin between 10.6% and 11.0% each year.
- Monthly sales fell sharply in November and December 2017, from about 1.07M in October to 0.63M and 0.50M. This should be checked before it is treated as a trend.
- Fan Shop earns about 46% of all profit (1.83M), followed by Apparel (0.88M) and Golf (0.50M).
- The three customer segments earn almost the same profit per order: Consumer 60.77, Corporate 60.56 and Home Office 58.66.
- Items sold at a loss cost 3.88M. About one order in three contains at least one of them.

**Delivery**
- The fastest shipping modes are the least reliable: First Class is late 95.3% of the time, Second Class 76.6%, Same Day 45.7% and Standard Class 38.1%.
- Items ship on average 3.50 days against 2.93 days scheduled.
- The late rate is about 55% in every market, so the problem is the shipping mode, not the region.

**Customers and orders**
- 57% of customers order more than once, with LATAM and Europe leading.
- The United States is the top country by sales (4.88M), followed by France, Mexico, Germany and Australia.
- 27,519 orders (42%) are stuck in pending payment, pending, on hold, suspected fraud or payment review. Pending payment alone holds 14,382.


## Data

| Item | Detail |
|---|---|
| Dataset | DataCo Smart Supply Chain orders (public dataset) |
| Period | January 2015 to January 2018 |
| Size | 180,519 order-item rows, 53 columns |
| Grain | One row is one item on an order |
| Coverage | 65,752 orders, 20,652 customers, 164 order countries, 5 markets, 11 departments |

The raw CSV is **not included** in this repository because of its size. Download it from its original source and follow [How to use this project](#how-to-use-this-project).

Two other files came with the data and were **not used** in the analysis: a column description file (used only as a reference) and a website access log, which has no order or customer key and cannot be linked to purchases.


## Data cleaning in SQL Server

All cleaning was done in SQL Server Management Studio, in a database called `DataCo`. The raw table is never edited. Every change is made on a working copy, `orders_clean`.

| # | Action | Result |
|---|---|---|
| 1 | Imported the CSV into `dbo.DataCoSupplyChainDataset` | 180,519 rows loaded and counted |
| 2 | Created the working copy `dbo.orders_clean` | Raw table kept as the backup |
| 3 | Dropped five columns: email, password, product description, product image, order zipcode | 53 columns reduced to 48 |
| 4 | Checked for duplicate rows on `Order_Item_Id` | None found |
| 5 | Converted text columns to integers and decimals | All number columns calculate correctly |
| 6 | Trimmed extra spaces in five text columns | Removed values such as `Health and Beauty ` |
| 7 | Filled 8 missing last names with `Unknown` | No blank last names |
| 8 | Changed `EE. UU.` to `United States` | 111,146 rows corrected |
| 9 | Repaired 3 rows where columns had shifted | Zipcode and state moved back |
| 10 | Checked accented letters in country and city names | Imported correctly |

**Validation:** SQL returns 180,519 rows, 65,752 orders and 36,784,735 in sales. The dashboard shows the same numbers.

A sample of the script:

```sql
-- Working copy
select * into dbo.orders_clean from dbo.DataCoSupplyChainDataset;

-- Trim spaces
update dbo.orders_clean
set Category_Name = trim(Category_Name),
    Department_Name = trim(Department_Name),
    Product_Name = trim(Product_Name);

-- Repair shifted rows
update dbo.orders_clean
set Customer_Zipcode = cast(Customer_State as int),
    Customer_State = Customer_City,
    Customer_City = 'Unknown'
where Customer_State in ('95758', '91732');
```

The full script is in [`sql/DataCo_Cleaning.sql`](sql/DataCo_Cleaning.sql).

---

## Data model and DAX measures

The clean table is loaded into Power BI as `DataCo Orders`. Because all the facts sit in one flat table, the model needs only one relationship, to a calendar table.

- **Date Table:** built with `CALENDARAUTO()`, with Year, Quarter, Month Number and Month columns. Month is sorted by Month Number.
- **Relationship:** `DataCo Orders[Order Date]` (many) to `Date Table[Date]` (one), single direction.

```dax
Total Sales        = SUM('DataCo Orders'[Sales])
Total Profit       = SUM('DataCo Orders'[Order_Profit_Per_Order])
Total Orders       = DISTINCTCOUNT('DataCo Orders'[Order_Id])
Profit Margin      = DIVIDE([Total Profit], [Total Sales])
Late Delivery Rate = DIVIDE(SUM('DataCo Orders'[Late_delivery_risk]),
                            COUNTROWS('DataCo Orders'))
Total Loss         = CALCULATE(SUM('DataCo Orders'[Order_Profit_Per_Order]),
                               'DataCo Orders'[Order_Profit_Per_Order] < 0)
Repeat Customers   = COUNTROWS(FILTER(VALUES('DataCo Orders'[Order_Customer_Id]),
                               [Total Orders] > 1))
```

Fifteen measures are used in total. They are all listed in the project report.

---

## Recommendations

1. **Review First Class and Second Class delivery promises.** They are late in about 95% and 77% of cases.
2. **Clear the payment backlog.** 14,382 orders are waiting in pending payment.
3. **Look at pricing and discounts on loss-making items.** The top five loss products lose about 2.4M between them.
4. **Investigate the late 2017 sales drop** before using it in a forecast.
5. **Protect Fan Shop.** It earns about 46% of all profit.
6. **Focus retention on LATAM and Europe,** which already lead on returning customers.

---

## Limitations

- 2018 contains January only, so it should not be compared with a full year.
- Late Delivery Rate uses the dataset's late-delivery flag and is counted per order item, not per order.
- Loss figures count only items with negative profit. A product can be a top profit earner overall and still appear among the biggest loss makers.
- Repeat customers by market overlap, because one customer can order in more than one market.
- Country, city and state names stay in Spanish, as in the source file.

---

## Repository structure

```
dataco-supply-chain-analysis/
├── README.md
├── DataCo_Supply_Chain_Dashboard.pbix
├── sql/
│   └── DataCo_Cleaning.sql
├── docs/
│   └── DataCo_Supply_Chain_Project_Report.docx
└── screenshots/
    ├── 01-executive-summary.png
    ├── 02-sales-and-profit.png
    ├── 03-delivery-performance.png
    └── 04-markets-and-orders.png
```

---

## How to use this project

**To explore the dashboard:** download `DataCo_Supply_Chain_Dashboard.pbix` and open it in Power BI Desktop.

**To rebuild it from scratch:**

1. Download the DataCo Smart Supply Chain CSV from its original source.
2. In SQL Server, create a database called `DataCo` and import the CSV as `dbo.DataCoSupplyChainDataset`, using the Import Flat File wizard with rich data type detection turned off.
3. Run `sql/DataCo_Cleaning.sql` to create the clean table `orders_clean`.
4. In Power BI Desktop, connect to your SQL Server, choose the `DataCo` database and load `orders_clean`.
5. Create the date table, the relationship and the measures described above.


````

Paste it into the README on GitHub (pencil icon, select all, paste), then click **Commit changes**. Tell me when it's in.
