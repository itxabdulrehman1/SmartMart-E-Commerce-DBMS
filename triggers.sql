-- ============================================================================
-- PROJECT: SmartMart
-- DESCRIPTION: Database AFTER Triggers for Inventory Automation and Auditing
-- TARGET ENGINE: SQL Server 2014
-- FILE: triggers.sql
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. TRIGGER: Sales.tr_OrderItems_AfterInsert (Deducts stock on order placement)
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Sales.tr_OrderItems_AfterInsert', 'TR') IS NOT NULL
BEGIN
    DROP TRIGGER Sales.tr_OrderItems_AfterInsert;
END;
GO

CREATE TRIGGER Sales.tr_OrderItems_AfterInsert
ON Sales.OrderItems
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- 1. Deduct physical stock levels in inventory
        UPDATE inv
        SET 
            inv.StockLevel = inv.StockLevel - i.Quantity,
            inv.LastUpdatedAt = GETDATE()
        FROM Catalog.Inventory inv
        INNER JOIN inserted i ON inv.ProductID = i.ProductID;

        -- 2. Verify stock levels did not drop below zero
        IF EXISTS (
            SELECT 1 
            FROM Catalog.Inventory inv
            INNER JOIN inserted i ON inv.ProductID = i.ProductID
            WHERE inv.StockLevel < 0
        )
        BEGIN
            -- Rollback transaction block if stock boundary is breached
            RAISERROR('Inventory levels cannot drop below zero. Stock allocation cancelled.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- 3. Log warning if stock levels drop below their reorder points
        INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
        SELECT 
            'WARN',
            NULL,
            'INVENTORY_REORDER_ALERT',
            'Catalog.Inventory',
            inv.InventoryID,
            'Product SKU ' + p.SKU + ' has dropped below its reorder point. Current stock: ' + CAST(inv.StockLevel AS VARCHAR(10)) + '.',
            GETDATE()
        FROM Catalog.Inventory inv
        INNER JOIN inserted i ON inv.ProductID = i.ProductID
        INNER JOIN Catalog.Products p ON inv.ProductID = p.ProductID
        WHERE inv.StockLevel <= inv.ReorderPoint;

    END TRY
    BEGIN CATCH
        -- Force rollback if trigger encounters unexpected exceptions
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END
        THROW;
    END CATCH
END;
GO

-- ----------------------------------------------------------------------------
-- 2. TRIGGER: Sales.tr_Orders_AfterUpdate_Cancel (Restores stock on cancel)
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Sales.tr_Orders_AfterUpdate_Cancel', 'TR') IS NOT NULL
BEGIN
    DROP TRIGGER Sales.tr_Orders_AfterUpdate_Cancel;
END;
GO

CREATE TRIGGER Sales.tr_Orders_AfterUpdate_Cancel
ON Sales.Orders
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Execute stock restoration only if the OrderStatus column was updated
    IF UPDATE(OrderStatus)
    BEGIN
        BEGIN TRY
            -- Check if order status transitioned to 'Cancelled'
            IF EXISTS (
                SELECT 1
                FROM inserted i
                INNER JOIN deleted d ON i.OrderID = d.OrderID
                WHERE i.OrderStatus = 'Cancelled' AND d.OrderStatus <> 'Cancelled'
            )
            BEGIN
                -- 1. Restore product stock levels
                UPDATE inv
                SET 
                    inv.StockLevel = inv.StockLevel + oi.Quantity,
                    inv.LastUpdatedAt = GETDATE()
                FROM Catalog.Inventory inv
                INNER JOIN Sales.OrderItems oi ON inv.ProductID = oi.ProductID
                INNER JOIN inserted i ON oi.OrderID = i.OrderID
                INNER JOIN deleted d ON i.OrderID = d.OrderID
                WHERE i.OrderStatus = 'Cancelled' AND d.OrderStatus <> 'Cancelled';

                -- 2. Write audit logging for the restored inventory
                INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
                SELECT 
                    'INFO',
                    NULL,
                    'INVENTORY_RESTORED',
                    'Catalog.Inventory',
                    oi.ProductID,
                    'Restored ' + CAST(oi.Quantity AS VARCHAR(10)) + ' units to stock due to cancellation of OrderID: ' + CAST(i.OrderID AS VARCHAR(10)),
                    GETDATE()
                FROM Sales.OrderItems oi
                INNER JOIN inserted i ON oi.OrderID = i.OrderID
                INNER JOIN deleted d ON i.OrderID = d.OrderID
                WHERE i.OrderStatus = 'Cancelled' AND d.OrderStatus <> 'Cancelled';
            END
        END TRY
        BEGIN CATCH
            IF @@TRANCOUNT > 0
            BEGIN
                ROLLBACK TRANSACTION;
            END
            THROW;
        END CATCH
    END
END;
GO

-- ----------------------------------------------------------------------------
-- 3. TRIGGER: Catalog.tr_Products_Audit (Logs catalog adjustments)
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Catalog.tr_Products_Audit', 'TR') IS NOT NULL
BEGIN
    DROP TRIGGER Catalog.tr_Products_Audit;
END;
GO

CREATE TRIGGER Catalog.tr_Products_Audit
ON Catalog.Products
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Case A: INSERT
    IF EXISTS(SELECT 1 FROM inserted) AND NOT EXISTS(SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
        SELECT 
            'INFO', 
            NULL, 
            'PRODUCT_CREATED', 
            'Catalog.Products', 
            i.ProductID, 
            'Product SKU ' + i.SKU + ' created. Base Price: $' + CAST(i.Price AS VARCHAR(20)) + '.', 
            GETDATE()
        FROM inserted i;
    END

    -- Case B: UPDATE
    IF EXISTS(SELECT 1 FROM inserted) AND EXISTS(SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
        SELECT 
            'INFO', 
            NULL, 
            'PRODUCT_UPDATED', 
            'Catalog.Products', 
            i.ProductID, 
            'Product SKU ' + i.SKU + ' updated. Price changed from $' + CAST(d.Price AS VARCHAR(20)) + ' to $' + CAST(i.Price AS VARCHAR(20)) + '.', 
            GETDATE()
        FROM inserted i
        INNER JOIN deleted d ON i.ProductID = d.ProductID
        WHERE i.Price <> d.Price OR i.ProductName <> d.ProductName OR i.CategoryID <> d.CategoryID;
    END

    -- Case C: DELETE
    IF NOT EXISTS(SELECT 1 FROM inserted) AND EXISTS(SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
        SELECT 
            'WARN', 
            NULL, 
            'PRODUCT_DELETED', 
            'Catalog.Products', 
            d.ProductID, 
            'Product SKU ' + d.SKU + ' deleted from active catalog list.', 
            GETDATE()
        FROM deleted d;
    END
END;
GO

-- ----------------------------------------------------------------------------
-- 4. TRIGGER: Sales.tr_Payments_Audit (Logs transaction states)
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Sales.tr_Payments_Audit', 'TR') IS NOT NULL
BEGIN
    DROP TRIGGER Sales.tr_Payments_Audit;
END;
GO

CREATE TRIGGER Sales.tr_Payments_Audit
ON Sales.Payments
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Case A: INSERT (New payment submission captured)
    IF EXISTS(SELECT 1 FROM inserted) AND NOT EXISTS(SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
        SELECT 
            CASE WHEN i.PaymentStatus = 'Failed' THEN 'FATAL' ELSE 'INFO' END,
            NULL,
            'PAYMENT_RECORDED',
            'Sales.Payments',
            i.PaymentID,
            'Payment of $' + CAST(i.AmountPaid AS VARCHAR(20)) + ' for OrderID ' + CAST(i.OrderID AS VARCHAR(10)) + 
            ' processed via ' + i.PaymentMethod + '. Ref: ' + i.TransactionReference + '. Status: ' + i.PaymentStatus + '.',
            GETDATE()
        FROM inserted i;
    END

    -- Case B: UPDATE (Payment status changes)
    IF EXISTS(SELECT 1 FROM inserted) AND EXISTS(SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
        SELECT 
            CASE WHEN i.PaymentStatus = 'Failed' THEN 'FATAL' ELSE 'INFO' END,
            NULL,
            'PAYMENT_STATUS_CHANGED',
            'Sales.Payments',
            i.PaymentID,
            'Payment status for OrderID ' + CAST(i.OrderID AS VARCHAR(10)) + ' changed from ' + d.PaymentStatus + ' to ' + i.PaymentStatus + '.',
            GETDATE()
        FROM inserted i
        INNER JOIN deleted d ON i.PaymentID = d.PaymentID
        WHERE i.PaymentStatus <> d.PaymentStatus;
    END
END;
GO

PRINT 'Triggers created successfully!';
GO
