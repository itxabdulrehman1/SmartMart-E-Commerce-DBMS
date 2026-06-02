-- ============================================================================
-- PROJECT: SmartMart
-- DESCRIPTION: Stored Procedures with Transaction Management and Error Handling
-- TARGET ENGINE: SQL Server 2014
-- FILE: stored_procedures.sql
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 0. USER-DEFINED TABLE TYPES (For passing arrays of items in T-SQL)
-- ----------------------------------------------------------------------------

IF TYPE_ID('Sales.OrderItemType') IS NOT NULL
BEGIN
    DROP TYPE Sales.OrderItemType;
END;
GO

CREATE TYPE Sales.OrderItemType AS TABLE (
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    Discount DECIMAL(5,2) NOT NULL DEFAULT 0.00
);
GO

-- ----------------------------------------------------------------------------
-- 1. PROCEDURE: Sales.sp_PlaceOrder
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Sales.sp_PlaceOrder', 'P') IS NOT NULL
BEGIN
    DROP PROCEDURE Sales.sp_PlaceOrder;
END;
GO

CREATE PROCEDURE Sales.sp_PlaceOrder
    @CustomerID INT,
    @ShippingAddress NVARCHAR(500),
    @Items Sales.OrderItemType READONLY,
    @OutOrderID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Enforce Serializable transaction boundary to prevent stock double-allocations
    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
    
    DECLARE @NewOrderID INT;
    DECLARE @SubTotal DECIMAL(12,2) = 0.00;
    DECLARE @TaxAmount DECIMAL(12,2) = 0.00;
    DECLARE @ShippingCost DECIMAL(12,2) = 10.00; -- Flat rate shipping

    BEGIN TRY
        -- Verify customer exists
        IF NOT EXISTS (SELECT 1 FROM Sales.Customers WHERE CustomerID = @CustomerID)
        BEGIN
            THROW 50001, 'Customer record does not exist. Transaction aborted.', 1;
        END

        -- Verify that items list is not empty
        IF NOT EXISTS (SELECT 1 FROM @Items)
        BEGIN
            THROW 50002, 'Cart cannot be empty. Order placement aborted.', 1;
        END

        BEGIN TRANSACTION;

        -- 1. Verify stock availability (LOCK rows with UPDLOCK)
        IF EXISTS (
            SELECT 1 
            FROM @Items it
            INNER JOIN Catalog.Inventory inv WITH (UPDLOCK) ON it.ProductID = inv.ProductID
            WHERE inv.StockLevel < it.Quantity
        )
        BEGIN
            THROW 50003, 'Insufficient stock levels for one or more products. Order aborted.', 1;
        END

        -- 2. Calculate SubTotal based on active product pricing
        SELECT @SubTotal = SUM(it.Quantity * COALESCE(p.DiscountPrice, p.Price))
        FROM @Items it
        INNER JOIN Catalog.Products p ON it.ProductID = p.ProductID;

        SET @TaxAmount = @SubTotal * 0.08; -- 8% sales tax

        -- 3. Write Order Header
        INSERT INTO Sales.Orders (CustomerID, OrderDate, OrderStatus, SubTotal, TaxAmount, ShippingCost)
        VALUES (@CustomerID, GETDATE(), 'Pending', @SubTotal, @TaxAmount, @ShippingCost);

        SET @NewOrderID = SCOPE_IDENTITY();
        SET @OutOrderID = @NewOrderID;

        -- 4. Write Order Lines (using Product-time pricing)
        INSERT INTO Sales.OrderItems (OrderID, ProductID, Quantity, UnitPrice, Discount)
        SELECT 
            @NewOrderID,
            it.ProductID,
            it.Quantity,
            COALESCE(p.DiscountPrice, p.Price),
            it.Discount
        FROM @Items it
        INNER JOIN Catalog.Products p ON it.ProductID = p.ProductID;

        -- 5. Deduct inventory quantities
        UPDATE inv
        SET 
            inv.StockLevel = inv.StockLevel - it.Quantity,
            inv.LastUpdatedAt = GETDATE()
        FROM Catalog.Inventory inv
        INNER JOIN @Items it ON inv.ProductID = it.ProductID;

        -- 6. Log transaction success
        INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
        VALUES ('INFO', NULL, 'PLACE_ORDER', 'Sales.Orders', @NewOrderID, 
                'Order successfully placed and stock allocated for OrderID: ' + CAST(@NewOrderID AS VARCHAR(10)), GETDATE());

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        -- Ensure active transactions roll back
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END

        -- Audit rollback failure details
        DECLARE @ErrorMsg NVARCHAR(4000) = ERROR_MESSAGE();
        INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
        VALUES ('ERROR', NULL, 'ORDER_ROLLBACK', 'Sales.Orders', NULL, 
                'Order placement failed. Error: ' + @ErrorMsg, GETDATE());

        -- Propagate exception
        THROW;
    END CATCH
END;
GO

-- ----------------------------------------------------------------------------
-- 2. PROCEDURE: Sales.sp_CancelOrder
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Sales.sp_CancelOrder', 'P') IS NOT NULL
BEGIN
    DROP PROCEDURE Sales.sp_CancelOrder;
END;
GO

CREATE PROCEDURE Sales.sp_CancelOrder
    @OrderID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    DECLARE @CurrentStatus VARCHAR(20);

    BEGIN TRY
        -- Fetch and evaluate active status of target order
        SELECT @CurrentStatus = OrderStatus FROM Sales.Orders WHERE OrderID = @OrderID;

        IF @CurrentStatus IS NULL
        BEGIN
            THROW 50004, 'Order record not found.', 1;
        END

        -- Block cancellation if already shipped
        IF @CurrentStatus IN ('Shipped', 'Cancelled', 'Refunded')
        BEGIN
            DECLARE @ErrStr NVARCHAR(200) = 'Orders with status ' + @CurrentStatus + ' cannot be cancelled.';
            THROW 50005, @ErrStr, 1;
        END

        BEGIN TRANSACTION;

        -- 1. Restore product stock levels back to Inventory
        UPDATE inv
        SET 
            inv.StockLevel = inv.StockLevel + oi.Quantity,
            inv.LastUpdatedAt = GETDATE()
        FROM Catalog.Inventory inv
        INNER JOIN Sales.OrderItems oi ON inv.ProductID = oi.ProductID
        WHERE oi.OrderID = @OrderID;

        -- 2. Update status flags on Order Header
        UPDATE Sales.Orders
        SET OrderStatus = 'Cancelled'
        WHERE OrderID = @OrderID;

        -- 3. Record log event
        INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
        VALUES ('WARN', NULL, 'CANCEL_ORDER', 'Sales.Orders', @OrderID, 
                'Order successfully cancelled and stock returned. OrderID: ' + CAST(@OrderID AS VARCHAR(10)), GETDATE());

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END

        DECLARE @ErrorMsg NVARCHAR(4000) = ERROR_MESSAGE();
        INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
        VALUES ('ERROR', NULL, 'CANCEL_ORDER_FAIL', 'Sales.Orders', @OrderID, 
                'Order cancellation failed. Error: ' + @ErrorMsg, GETDATE());

        THROW;
    END CATCH
END;
GO

-- ----------------------------------------------------------------------------
-- 3. PROCEDURE: Catalog.sp_AddProduct
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Catalog.sp_AddProduct', 'P') IS NOT NULL
BEGIN
    DROP PROCEDURE Catalog.sp_AddProduct;
END;
GO

CREATE PROCEDURE Catalog.sp_AddProduct
    @CategoryID INT,
    @ProductName NVARCHAR(150),
    @SKU VARCHAR(50),
    @Price DECIMAL(12,2),
    @DiscountPrice DECIMAL(12,2),
    @Description NVARCHAR(MAX),
    @JSONAttributes VARCHAR(MAX),
    @WarehouseLocation VARCHAR(50),
    @OutProductID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    DECLARE @NewProductID INT;

    BEGIN TRY
        -- SKU uniqueness validation
        IF EXISTS (SELECT 1 FROM Catalog.Products WHERE SKU = @SKU)
        BEGIN
            THROW 50006, 'SKU code already exists in catalog.', 1;
        END

        -- Category validation
        IF NOT EXISTS (SELECT 1 FROM Catalog.Categories WHERE CategoryID = @CategoryID)
        BEGIN
            THROW 50007, 'Target category ID not found in database.', 1;
        END

        BEGIN TRANSACTION;

        -- 1. Insert product details
        INSERT INTO Catalog.Products (CategoryID, ProductName, SKU, Price, DiscountPrice, Description, JSONAttributes, IsDiscontinued, CreatedAt)
        VALUES (@CategoryID, @ProductName, @SKU, @Price, @DiscountPrice, @Description, @JSONAttributes, 0, GETDATE());

        SET @NewProductID = SCOPE_IDENTITY();
        SET @OutProductID = @NewProductID;

        -- 2. Automatically generate Inventory slot with zero base quantity
        INSERT INTO Catalog.Inventory (ProductID, StockLevel, ReorderPoint, WarehouseLocation, LastUpdatedAt)
        VALUES (@NewProductID, 0, 10, @WarehouseLocation, GETDATE());

        -- 3. Logging
        INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
        VALUES ('INFO', NULL, 'ADD_PRODUCT', 'Catalog.Products', @NewProductID, 
                'Product added and inventory record initialized. SKU: ' + @SKU, GETDATE());

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END
        THROW;
    END CATCH
END;
GO

-- ----------------------------------------------------------------------------
-- 4. PROCEDURE: Catalog.sp_UpdateInventory
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Catalog.sp_UpdateInventory', 'P') IS NOT NULL
BEGIN
    DROP PROCEDURE Catalog.sp_UpdateInventory;
END;
GO

CREATE PROCEDURE Catalog.sp_UpdateInventory
    @ProductID INT,
    @QuantityChange INT, -- Positive to restock, negative to deduct
    @Reason VARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    DECLARE @NewStock INT;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Catalog.Inventory WHERE ProductID = @ProductID)
        BEGIN
            THROW 50008, 'Product inventory record not found.', 1;
        END

        BEGIN TRANSACTION;

        -- 1. Apply adjustments
        UPDATE Catalog.Inventory
        SET 
            StockLevel = StockLevel + @QuantityChange,
            LastUpdatedAt = GETDATE()
        WHERE ProductID = @ProductID;

        -- 2. Verify adjustment validity (Prevent negative stock)
        SELECT @NewStock = StockLevel FROM Catalog.Inventory WHERE ProductID = @ProductID;

        IF @NewStock < 0
        BEGIN
            THROW 50009, 'Stock cannot drop below zero. Transaction aborted.', 1;
        END

        -- 3. Log historical changes to AuditLogs
        INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
        VALUES ('INFO', NULL, 'UPDATE_INVENTORY', 'Catalog.Inventory', @ProductID, 
                'Inventory modified. ProductID: ' + CAST(@ProductID AS VARCHAR(10)) + 
                '. Change: ' + CAST(@QuantityChange AS VARCHAR(15)) + 
                '. Reason: ' + @Reason + '. New level: ' + CAST(@NewStock AS VARCHAR(15)), GETDATE());

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END
        THROW;
    END CATCH
END;
GO

-- ----------------------------------------------------------------------------
-- 5. PROCEDURE: Sales.sp_GenerateInvoice
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Sales.sp_GenerateInvoice', 'P') IS NOT NULL
BEGIN
    DROP PROCEDURE Sales.sp_GenerateInvoice;
END;
GO

CREATE PROCEDURE Sales.sp_GenerateInvoice
    @OrderID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Ensure transaction isolation does not block reads
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    -- Return ResultSet 1: Header Invoice Data
    SELECT 
        o.OrderID,
        o.CustomerID,
        o.OrderDate,
        o.OrderStatus,
        c.FirstName + ' ' + c.LastName AS CustomerName,
        c.BillingAddress,
        c.ShippingAddress,
        c.Phone,
        u.Email,
        p.PaymentMethod,
        p.TransactionReference,
        p.PaymentStatus,
        o.SubTotal,
        o.TaxAmount,
        o.ShippingCost,
        o.TotalAmount
    FROM Sales.Orders o
    INNER JOIN Sales.Customers c ON o.CustomerID = c.CustomerID
    INNER JOIN Security.Users u ON c.UserID = u.UserID
    LEFT JOIN Sales.Payments p ON o.OrderID = p.OrderID
    WHERE o.OrderID = @OrderID;

    -- Return ResultSet 2: Itemized Line Details
    SELECT 
        oi.OrderItemID,
        p.ProductName,
        p.SKU,
        oi.Quantity,
        oi.UnitPrice AS BaseUnitPrice,
        oi.Discount AS DiscountPercent,
        -- Calculated net value: (Qty * Price) - (Discount% value)
        CAST((oi.Quantity * oi.UnitPrice) * (1 - (oi.Discount / 100)) AS DECIMAL(12,2)) AS LineTotalNet
    FROM Sales.OrderItems oi
    INNER JOIN Catalog.Products p ON oi.ProductID = p.ProductID
    WHERE oi.OrderID = @OrderID;
END;
GO

-- ----------------------------------------------------------------------------
-- 6. PROCEDURE: Sales.sp_GetCustomerOrders
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Sales.sp_GetCustomerOrders', 'P') IS NOT NULL
BEGIN
    DROP PROCEDURE Sales.sp_GetCustomerOrders;
END;
GO

CREATE PROCEDURE Sales.sp_GetCustomerOrders
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    -- Return user order lists with totals and item counts
    SELECT 
        o.OrderID,
        o.OrderDate,
        o.OrderStatus,
        COALESCE(p.PaymentStatus, 'Unpaid') AS PaymentStatus,
        COUNT(oi.OrderItemID) AS DistinctItemsCount,
        SUM(oi.Quantity) AS TotalUnitsCount,
        o.TotalAmount
    FROM Sales.Orders o
    LEFT JOIN Sales.OrderItems oi ON o.OrderID = oi.OrderID
    LEFT JOIN Sales.Payments p ON o.OrderID = p.OrderID
    WHERE o.CustomerID = @CustomerID
    GROUP BY 
        o.OrderID, 
        o.OrderDate, 
        o.OrderStatus, 
        p.PaymentStatus, 
        o.TotalAmount
    ORDER BY o.OrderDate DESC;
END;
GO

-- ----------------------------------------------------------------------------
-- 7. PROCEDURE: Catalog.sp_TopSellingProducts
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Catalog.sp_TopSellingProducts', 'P') IS NOT NULL
BEGIN
    DROP PROCEDURE Catalog.sp_TopSellingProducts;
END;
GO

CREATE PROCEDURE Catalog.sp_TopSellingProducts
    @TopN INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    -- Return Top N products by sales quantity
    SELECT TOP (@TopN)
        p.ProductID,
        p.ProductName,
        p.SKU,
        c.CategoryName,
        SUM(oi.Quantity) AS TotalUnitsSold,
        SUM(CAST((oi.Quantity * oi.UnitPrice) * (1 - (oi.Discount / 100)) AS DECIMAL(12,2))) AS RevenueGenerated,
        COALESCE(inv.StockLevel, 0) AS CurrentStockOnHand
    FROM Sales.OrderItems oi
    INNER JOIN Catalog.Products p ON oi.ProductID = p.ProductID
    INNER JOIN Catalog.Categories c ON p.CategoryID = c.CategoryID
    LEFT JOIN Catalog.Inventory inv ON p.ProductID = inv.ProductID
    GROUP BY 
        p.ProductID, 
        p.ProductName, 
        p.SKU, 
        c.CategoryName, 
        inv.StockLevel
    ORDER BY TotalUnitsSold DESC;
END;
GO

PRINT 'Stored Procedures created successfully!';
GO
