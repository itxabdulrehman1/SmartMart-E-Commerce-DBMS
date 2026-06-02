-- ============================================================================
-- PROJECT: SmartMart
-- DESCRIPTION: Database View Creation Script (Standard and Indexed Views)
-- TARGET ENGINE: SQL Server 2014
-- FILE: create_views.sql
-- ============================================================================

PRINT 'Creating Views...';
GO

-- 1. Standard View: Active Product Catalog Security Boundary
-- Description: Exposes active products and category details. Restricts access 
--              to discontinued columns and sensitive warehouse tracking.
IF OBJECT_ID('Catalog.vw_ActiveProductCatalog', 'V') IS NOT NULL
    DROP VIEW Catalog.vw_ActiveProductCatalog;
GO

CREATE VIEW Catalog.vw_ActiveProductCatalog
WITH SCHEMABINDING
AS
SELECT 
    p.ProductID, 
    p.CategoryID, 
    c.CategoryName, 
    p.ProductName, 
    p.SKU, 
    p.Price, 
    p.DiscountPrice, 
    p.Description, 
    p.JSONAttributes
FROM Catalog.Products p
INNER JOIN Catalog.Categories c ON p.CategoryID = c.CategoryID
WHERE p.IsDiscontinued = 0;
GO

PRINT 'Created View: Catalog.vw_ActiveProductCatalog';
GO

-- 2. Indexed View (Materialized): Category Sales Summary
-- Description: Materializes category sales metrics to optimize dashboard performance.
-- Requirements: SCHEMABINDING, two-part table names, COUNT_BIG(*) for aggregations.
IF OBJECT_ID('Sales.vw_CategorySalesSummary', 'V') IS NOT NULL
BEGIN
    -- Drop associated index first
    IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_vw_CategorySalesSummary' AND object_id = OBJECT_ID('Sales.vw_CategorySalesSummary'))
        DROP INDEX IX_vw_CategorySalesSummary ON Sales.vw_CategorySalesSummary;
        
    DROP VIEW Sales.vw_CategorySalesSummary;
END
GO

CREATE VIEW Sales.vw_CategorySalesSummary
WITH SCHEMABINDING
AS
SELECT 
    c.CategoryID,
    c.CategoryName,
    SUM(oi.Quantity * oi.UnitPrice) AS TotalSales,
    COUNT_BIG(*) AS TotalTransactionsCount
FROM Sales.OrderItems oi
INNER JOIN Catalog.Products p ON oi.ProductID = p.ProductID
INNER JOIN Catalog.Categories c ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryID, c.CategoryName;
GO

-- Materialize the view on disk by creating a unique clustered index
CREATE UNIQUE CLUSTERED INDEX IX_vw_CategorySalesSummary
ON Sales.vw_CategorySalesSummary (CategoryID);
GO

PRINT 'Created Materialized View: Sales.vw_CategorySalesSummary';
GO
