# Sales & Operations KPI Dashboard (Power BI)

Interactive 3-page Power BI dashboard built on a 10-table MySQL sales database, tracking revenue, targets, products, customers, deliveries and payments.

**Tools:** Power BI (Power Query, DAX, star-schema model), MySQL (views, CTEs, window functions)

## Data model
- **Fact table:** `vw_fact_sales` (one row per order line)
- **Dimensions:** Date, Products, Categories, Customers, Employees, Departments
- **Operations tables:** `vw_shipments`, `vw_payments`
- Star schema with single-direction 1-to-many relationships. The Date table is marked as the date table.

## SQL layer (`sql/views.sql`)
Reporting views built with JOINs, a CTE (`vw_employee_sales`), a window function (`RANK() OVER` in `vw_product_sales`) and `DATEDIFF` / `CASE` for delivery and payment KPIs.

## DAX measures (`dax/measures.dax`)
Total Revenue, Orders, AOV, **YoY %**, **MoM %**, **YTD**, **Target vs Actual / Achievement %**, **RANKX** product and employee ranking, Avg Delivery Days, Late Delivery %, Avg Days to Pay.

## Dashboard pages
| Page | Visuals |
|---|---|
| **1. Executive Summary** | KPI cards (Revenue, Orders, AOV, YoY %), monthly revenue trend vs last year, achievement gauge, slicers (Year, Department, Category) |
| **2. Sales Analysis** | Top 10 products (bar), revenue by category (donut), employee leaderboard with conditional formatting, city map / matrix |
| **3. Operations** | Avg delivery days by month, late-delivery %, shipment status, payment-mode split, days-to-pay distribution, drill-through to order detail |

![Executive](screenshots/1_executive.png)
![Sales](screenshots/2_sales.png)
![Operations](screenshots/3_operations.png)

## Open the dashboard
The `powerbi/` folder is a **Power BI Project (.pbip)**: model, measures and report pages are stored as text files, so the whole dashboard is version-controlled in this repo.
1. In Power BI Desktop: File → Options → Preview features → turn on **Power BI Project (.pbip) save option** and **Store semantic model using TMDL format**, then restart
2. Open `powerbi/SalesKPI.pbip`
3. If the data folder is different on your PC: Transform data → Manage parameters → set `DataFolder` to this repo's `data\` folder → Refresh
4. File → Save As → `.pbix` to get a single-file version

## How to rebuild
1. Run `sql/schema.sql`, load `data/*.csv` into MySQL, then run `sql/views.sql`
2. In Power BI Desktop: Get Data → MySQL → load the views plus `products`, `categories`, `customers`, `employees`, `departments`
3. Create the Date table and measures from `dax/measures.dax`
4. Build the relationships (star schema) and the 3 pages above

(Alternatively, load the CSVs in `/data` directly.)

---
Author: **Jeevithan T** · [LinkedIn](https://www.linkedin.com/in/jeevithan-t-5638a5266/)
