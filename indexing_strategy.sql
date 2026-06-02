-- ============================================================================
-- PROJECT: SmartMart
-- DESCRIPTION: Indexing Strategy and Scripts
-- TARGET ENGINE: SQL Server 2014
-- FILE: indexing_strategy.sql
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. CLUSTERED INDEXES (PK Default Alignment)
-- ----------------------------------------------------------------------------
-- Note: Clustered indexes define the physical storage order of table rows.
-- In our schema DDL (create_tables.sql), clustered indexes were created 
-- automatically by declaring PRIMARY KEY CLUSTERED constraints on:
--   - Security.Roles (RoleID)
--   - Security.Users (UserID)
--   - Security.UserRoles (UserID, RoleID) -- Composite
--   - Catalog.Categories (CategoryID)
--   - Catalog.Products (ProductID)
--   - Catalog.Inventory (InventoryID)
--   - Sales.Customers (CustomerID)
--   - Sales.Orders (OrderID)
--   - Sales.OrderItems (OrderItemID)
--   - Sales.Payments (PaymentID)
--   - Sales.Reviews (ReviewID)
--   - Audit.AuditLogs (LogID)
--
-- Performance Impact: Primary key lookups (e.g., SELECT * FROM Users WHERE UserID = X)
-- resolve as a direct clustered index seek in O(log N) time.
-- ----------------------------------------------------------------------------


-- ----------------------------------------------------------------------------
-- 2. NON-CLUSTERED INDEXES ON FOREIGN KEYS (Join Optimization)
-- ----------------------------------------------------------------------------
-- SQL Server does not automatically index Foreign Keys. Explicit Non-Clustered 
-- Indexes (NCIs) are critical to optimize JOIN operations and prevent table scans.

PRINT 'Creating Foreign Key Non-Clustered Indexes...';

-- Optimize Product to Category joins
IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Products_CategoryID' AND object_id = OBJECT_ID('Catalog.Products'))
    DROP INDEX IX_Products_CategoryID ON Catalog.Products;
GO
CREATE NONCLUSTERED INDEX IX_Products_CategoryID
ON Catalog.Products (CategoryID);
GO

-- Optimize Order items joins to Parent Orders
IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_OrderItems_OrderID' AND object_id = OBJECT_ID('Sales.OrderItems'))
    DROP INDEX IX_OrderItems_OrderID ON Sales.OrderItems;
GO
CREATE NONCLUSTERED INDEX IX_OrderItems_OrderID
ON Sales.OrderItems (OrderID);
GO

-- Optimize Order items joins to Products catalog
IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_OrderItems_ProductID' AND object_id = OBJECT_ID('Sales.OrderItems'))
    DROP INDEX IX_OrderItems_ProductID ON Sales.OrderItems;
GO
CREATE NONCLUSTERED INDEX IX_OrderItems_ProductID
ON Sales.OrderItems (ProductID);
GO

-- Optimize Customer reviews joins to Products
IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Reviews_ProductID' AND object_id = OBJECT_ID('Sales.Reviews'))
    DROP INDEX IX_Reviews_ProductID ON Sales.Reviews;
GO
CREATE NONCLUSTERED INDEX IX_Reviews_ProductID
ON Sales.Reviews (ProductID);
GO

-- Optimize System auditing joins to Users
IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_AuditLogs_UserID' AND object_id = OBJECT_ID('Audit.AuditLogs'))
    DROP INDEX IX_AuditLogs_UserID ON Audit.AuditLogs;
GO
CREATE NONCLUSTERED INDEX IX_AuditLogs_UserID
ON Audit.AuditLogs (UserID);
GO


-- ----------------------------------------------------------------------------
-- 3. COVERING & COMPOSITE INDEXES (Query Resolution Optimizers)
-- ----------------------------------------------------------------------------
-- Covering indexes satisfy the entire SELECT statement directly from the NCI 
-- leaf nodes, bypassing key lookups on base data pages using INCLUDE syntax.

PRINT 'Creating Covered and Composite Indexes...';

-- A. Optimize Customer Order History Dashboard Queries
-- Target Query: Get order history for a customer (filtered by CustomerID, sorted by OrderDate DESC)
IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Orders_CustomerID_OrderDate_Cover' AND object_id = OBJECT_ID('Sales.Orders'))
    DROP INDEX IX_Orders_CustomerID_OrderDate_Cover ON Sales.Orders;
GO
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID_OrderDate_Cover
ON Sales.Orders (CustomerID, OrderDate DESC)
INCLUDE (OrderStatus, SubTotal, TaxAmount, ShippingCost);
GO
-- Why: Houses sorting keys on disk. The include block prevents key lookup queries 
-- on Sales.Orders during customer history queries.

-- B. Optimize Product Catalog Navigation & Filters
-- Target Query: Browse active products by category (filtered by CategoryID, IsDiscontinued)
IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Products_Category_Active_Cover' AND object_id = OBJECT_ID('Catalog.Products'))
    DROP INDEX IX_Products_Category_Active_Cover ON Catalog.Products;
GO
CREATE NONCLUSTERED INDEX IX_Products_Category_Active_Cover
ON Catalog.Products (CategoryID, IsDiscontinued)
INCLUDE (ProductName, SKU, Price, DiscountPrice);
GO
-- Why: Drastically accelerates public storefront category browsing, filtering out 
-- discontinued lines and fetching retail prices instantly.

-- C. Optimize Stored Procedure: Catalog.sp_TopSellingProducts
-- Target Query: Aggregating line items, sum sales quantities by product
IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_OrderItems_Product_Qty_Cover' AND object_id = OBJECT_ID('Sales.OrderItems'))
    DROP INDEX IX_OrderItems_Product_Qty_Cover ON Sales.OrderItems;
GO
CREATE NONCLUSTERED INDEX IX_OrderItems_Product_Qty_Cover
ON Sales.OrderItems (ProductID)
INCLUDE (Quantity, UnitPrice, Discount, OrderID);
GO
-- Why: Satisfies sales volume aggregation and revenue calculations directly 
-- from the index page structures.

-- D. Optimize Chronological Auditing Lookups
-- Target Query: Fetch system logs sorted by severity and timestamp
IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_AuditLogs_Severity_Date' AND object_id = OBJECT_ID('Audit.AuditLogs'))
    DROP INDEX IX_AuditLogs_Severity_Date ON Audit.AuditLogs;
GO
CREATE NONCLUSTERED INDEX IX_AuditLogs_Severity_Date
ON Audit.AuditLogs (LogSeverity, LoggedAt DESC)
INCLUDE (ActionPerformed, AffectedTable);
GO
-- Why: Enhances security monitoring panels filtering for 'ERROR' or 'FATAL' logs.
