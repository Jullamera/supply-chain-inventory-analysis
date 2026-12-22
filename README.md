# Inventory Coverage & Delivery Risk
## Dashboard Preview

![Inventory Coverage & Delivery Risk dashboard](supply_chain_dashboard.png)
## Objective
Identify products that may run out before their next expected delivery.

## Tools
SQL Server, SQL Server Management Studio, and Power BI.

## Analysis
Combined inventory, supplier, purchase order, and sales data.
Calculated average daily sales, days of inventory coverage,
and time until the next expected delivery.

## Findings
Flagged 9 of 227 products (4.0%) for potential stock gaps:
6 from Fabrikam and 3 from Litware.

## Limitations
Uses Microsoft WideWorldImporters sample data and a reference
date of May 31, 2016. Assumes demand follows the previous
90-day average. Results indicate potential risks, not
confirmed stockouts. Inventory balances were not independently
verified as a historical snapshot for the reference date.

## How to Use

### View the results
Open the PDF report or dashboard preview image.

### Reproduce the analysis
1. Restore Microsoft's WideWorldImporters sample database
   in SQL Server.
2. Run Inventory_Coverage_Analysis.sql in SSMS to create
   the dbo.InventoryCoverage view.
3. Open the .pbix file in Power BI Desktop.
4. Update the SQL Server connection to your server and
   the WideWorldImporters database.
5. Refresh the report.

The analysis uses a fixed reference date of May 31, 2016.
