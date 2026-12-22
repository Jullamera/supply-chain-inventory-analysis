/*
Project: Inventory Coverage & Delivery Risk
Source: Microsoft WideWorldImporters sample database
Reference date: May 31, 2016
Purpose: Identify potential inventory gaps before expected deliveries.
*/
USE WideWorldImporters;
GO

CREATE OR ALTER VIEW dbo.InventoryCoverage AS
WITH OpenPurchases AS(
SELECT
	pl.StockItemID,
    p.StockItemName,
    SUM((OrderedOuters - ReceivedOuters) * p.QuantityPerOuter) AS OpenPurchaseUnits,
	MIN(po.ExpectedDeliveryDate) AS NextExpectedDeliveryDate
FROM Purchasing.PurchaseOrderLines AS pl
JOIN Warehouse.StockItems AS p
    ON pl.StockItemID = p.StockItemID
JOIN Purchasing.PurchaseOrders AS po
    ON pl.PurchaseOrderID = po.PurchaseOrderID
WHERE 
    IsOrderLineFinalized = 0 
    AND OrderedOuters > ReceivedOuters
    AND pl.PackageTypeID = p.OuterPackageID
    AND p.QuantityPerOuter > 0
    AND po.IsOrderFinalized = 0
GROUP BY pl.StockItemID, p.StockItemName
),
SalesDemand AS (
SELECT
	il.StockItemID,
	SUM(il.Quantity) AS UnitsSold90Days,
	SUM(il.Quantity) / 90.0 AS AverageDailyUnits
FROM Sales.Invoices AS i
JOIN Sales.InvoiceLines AS il
	ON i.InvoiceID = il.InvoiceID
WHERE
	i.IsCreditNote = 0
	AND il.Quantity > 0
	AND i.InvoiceDate > DATEADD(DAY, -90, '2016-05-31')
	AND i.InvoiceDate <= '2016-05-31'
GROUP BY il.StockItemID
)
SELECT
	h.StockItemID,
    p.StockItemName,
    s.SupplierName,
    h.QuantityOnHand,
    h.ReorderLevel,
    h.TargetStockLevel,
    COALESCE(op.OpenPurchaseUnits, 0) AS OpenPurchaseUnits,
    d.UnitsSold90Days,
    d.AverageDailyUnits,
	h.QuantityOnHand / NULLIF(d.AverageDailyUnits, 0) AS DaysOfCover,
	op.NextExpectedDeliveryDate,
	DATEDIFF(DAY, '2016-05-31', op.NextExpectedDeliveryDate) AS DaysUntilNextExpectedDelivery,
    CASE
        WHEN d.AverageDailyUnits IS NULL OR d.AverageDailyUnits = 0
            THEN 'Insufficient sales data'
        WHEN op.NextExpectedDeliveryDate IS NULL
            THEN 'No dated incoming order'
        WHEN op.NextExpectedDeliveryDate < '2016-05-31'
            THEN 'Overdue delivery - review'
        WHEN h.QuantityOnHand / NULLIF(d.AverageDailyUnits, 0) < DATEDIFF(DAY, '2016-05-31', op.NextExpectedDeliveryDate)
            THEN 'Potential stock gap'
        ELSE 'Projected cover until delivery'
    END AS CoverageStatus
FROM Warehouse.StockItemHoldings AS h

JOIN Warehouse.StockItems AS p
    ON h.StockItemID = p.StockItemID

JOIN Purchasing.Suppliers AS s
    ON p.SupplierID = s.SupplierID

LEFT JOIN OpenPurchases AS op
    ON h.StockItemID = op.StockItemID

LEFT JOIN SalesDemand AS d
    ON h.StockItemID = d.StockItemID;