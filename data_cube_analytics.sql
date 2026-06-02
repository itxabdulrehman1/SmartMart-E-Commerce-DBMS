-- ============================================================================
-- PROJECT: SmartMart
-- DESCRIPTION: Advanced Multi-dimensional Data Cube Queries (CUBE & ROLLUP)
-- TARGET ENGINE: SQL Server 2014
-- FILE: data_cube_analytics.sql
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. SALES ANALYTICS: Multi-dimensional Time & Status Cube (CUBE)
-- Description: Generates all possible combinations of aggregations for Order Year, 
--              Order Month, and Order Status. It produces subtotals for each year, 
--              each month, each status, and a database grand total.
-- ----------------------------------------------------------------------------
PRINT 'Running Sales Analytics Cube...';
GO

SELECT 
    YEAR(O.OrderDate) AS OrderYear,
    MONTH(O.OrderDate) AS OrderMonth,
    O.OrderStatus,
    COUNT(DISTINCT O.OrderID) AS OrderCount,
    SUM(O.TotalAmount) AS TotalSalesAmount,
    AVG(O.TotalAmount) AS AvgOrderValue,
    
    -- GROUPING returns 1 if the column is aggregated (part of a subtotal) and 0 if it is not.
    GROUPING(YEAR(O.OrderDate)) AS IsYearSubtotal,
    GROUPING(MONTH(O.OrderDate)) AS IsMonthSubtotal,
    GROUPING(O.OrderStatus) AS IsStatusSubtotal
FROM Sales.Orders O
GROUP BY CUBE (YEAR(O.OrderDate), MONTH(O.OrderDate), O.OrderStatus)
ORDER BY 
    IsYearSubtotal, 
    OrderYear, 
    IsMonthSubtotal, 
    OrderMonth, 
    IsStatusSubtotal, 
    O.OrderStatus;
GO

-- ----------------------------------------------------------------------------
-- 2. PRODUCT ANALYTICS: Hierarchical Category & Product Rollup (ROLLUP)
-- Description: Generates hierarchical sales aggregations. It groups from Parent 
--              Category down to Product Category and specific Product Name, 
--              producing subtotals for each hierarchy level (e.g. parent totals, 
--              child category totals, product totals, and a grand total).
-- ----------------------------------------------------------------------------
PRINT 'Running Hierarchical Product Rollup...';
GO

SELECT 
    COALESCE(PC.CategoryName, 'Top-Level') AS ParentCategoryName,
    COALESCE(C.CategoryName, 'All Child Categories') AS CategoryName,
    COALESCE(P.ProductName, 'All Products') AS ProductName,
    SUM(OI.Quantity) AS UnitsSold,
    SUM(OI.Quantity * OI.UnitPrice) AS GrossSales,
    SUM((OI.Quantity * OI.UnitPrice) * OI.Discount / 100.0) AS TotalDiscountsGiven,
    SUM((OI.Quantity * OI.UnitPrice) - ((OI.Quantity * OI.UnitPrice) * OI.Discount / 100.0)) AS NetSales,
    
    GROUPING(PC.CategoryName) AS IsParentAggregated,
    GROUPING(C.CategoryName) AS IsCategoryAggregated,
    GROUPING(P.ProductName) AS IsProductAggregated
FROM Sales.OrderItems OI
INNER JOIN Catalog.Products P ON OI.ProductID = P.ProductID
INNER JOIN Catalog.Categories C ON P.CategoryID = C.CategoryID
LEFT JOIN Catalog.Categories PC ON C.ParentCategoryID = PC.CategoryID
GROUP BY ROLLUP (PC.CategoryName, C.CategoryName, P.ProductName)
ORDER BY 
    IsParentAggregated, 
    ParentCategoryName, 
    IsCategoryAggregated, 
    CategoryName, 
    IsProductAggregated, 
    ProductName;
GO

-- ----------------------------------------------------------------------------
-- 3. CUSTOMER ANALYTICS: Spend & Order Status Matrix Cube (CUBE)
-- Description: Groups by Customer Name and Order Status using CUBE to evaluate
--              spending patterns and the transaction state distributions per customer.
-- ----------------------------------------------------------------------------
PRINT 'Running Customer Spending Cube...';
GO

SELECT 
    COALESCE(C.FirstName + ' ' + C.LastName, 'All Customers') AS CustomerName,
    COALESCE(O.OrderStatus, 'All Statuses') AS OrderStatus,
    COUNT(O.OrderID) AS OrderCount,
    SUM(O.TotalAmount) AS TotalSpent,
    AVG(O.TotalAmount) AS AverageOrderSize,
    
    GROUPING(C.FirstName + ' ' + C.LastName) AS IsCustomerSubtotal,
    GROUPING(O.OrderStatus) AS IsStatusSubtotal
FROM Sales.Orders O
INNER JOIN Sales.Customers C ON O.CustomerID = C.CustomerID
GROUP BY CUBE (C.FirstName + ' ' + C.LastName, O.OrderStatus)
ORDER BY 
    IsCustomerSubtotal, 
    CustomerName, 
    IsStatusSubtotal, 
    OrderStatus;
GO

-- ----------------------------------------------------------------------------
-- 4. CROSS-DIMENSIONAL ANALYTICS: Customer City & Product Category Interactions (CUBE)
-- Description: Analyzes interactions between customer locations (Billing Address)
--              and the product categories they buy. This is highly useful for
--              analyzing regional preferences and distribution logistics.
-- ----------------------------------------------------------------------------
PRINT 'Running Regional Product Categories Cube...';
GO

SELECT 
    COALESCE(C.BillingAddress, 'All Regions/Addresses') AS BillingAddress,
    COALESCE(Cat.CategoryName, 'All Product Categories') AS CategoryName,
    SUM(OI.Quantity) AS TotalUnitsPurchased,
    SUM(OI.Quantity * OI.UnitPrice) AS TotalSalesAmount,
    
    GROUPING(C.BillingAddress) AS IsRegionSubtotal,
    GROUPING(Cat.CategoryName) AS IsCategorySubtotal
FROM Sales.OrderItems OI
INNER JOIN Catalog.Products P ON OI.ProductID = P.ProductID
INNER JOIN Catalog.Categories Cat ON P.CategoryID = Cat.CategoryID
INNER JOIN Sales.Orders O ON OI.OrderID = O.OrderID
INNER JOIN Sales.Customers C ON O.CustomerID = C.CustomerID
GROUP BY CUBE (C.BillingAddress, Cat.CategoryName)
ORDER BY 
    IsRegionSubtotal, 
    BillingAddress, 
    IsCategorySubtotal, 
    CategoryName;
GO

-- ----------------------------------------------------------------------------
-- 5. PAYMENT AUDIT ROLLUP: Time & Payment Method Details (ROLLUP)
-- Description: Displays a rolling timeline of payment collections. It aggregates 
--              Year -> Month -> Payment Method -> Payment Status, allowing
--              finance departments to trace cash flows and failed transactions.
-- ----------------------------------------------------------------------------
PRINT 'Running Payment Transaction Rollup...';
GO

SELECT 
    YEAR(P.PaymentDate) AS PaymentYear,
    MONTH(P.PaymentDate) AS PaymentMonth,
    COALESCE(P.PaymentMethod, 'All Methods') AS PaymentMethod,
    COALESCE(P.PaymentStatus, 'All Statuses') AS PaymentStatus,
    COUNT(P.PaymentID) AS PaymentCount,
    SUM(P.AmountPaid) AS TotalAmountCollected,
    
    GROUPING(YEAR(P.PaymentDate)) AS IsYearAggregated,
    GROUPING(MONTH(P.PaymentDate)) AS IsMonthAggregated,
    GROUPING(P.PaymentMethod) AS IsMethodAggregated,
    GROUPING(P.PaymentStatus) AS IsStatusAggregated
FROM Sales.Payments P
GROUP BY ROLLUP (YEAR(P.PaymentDate), MONTH(P.PaymentDate), P.PaymentMethod, P.PaymentStatus)
ORDER BY 
    IsYearAggregated, 
    PaymentYear, 
    IsMonthAggregated, 
    PaymentMonth, 
    IsMethodAggregated, 
    PaymentMethod, 
    IsStatusAggregated, 
    PaymentStatus;
GO
