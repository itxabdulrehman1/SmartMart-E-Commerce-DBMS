-- ============================================================================
-- PROJECT: SmartMart
-- DESCRIPTION: User-Defined Functions (UDFs)
-- TARGET ENGINE: SQL Server 2014
-- FILE: user_defined_functions.sql
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. FUNCTION: Sales.fn_CalculateDiscount
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Sales.fn_CalculateDiscount', 'FN') IS NOT NULL
BEGIN
    DROP FUNCTION Sales.fn_CalculateDiscount;
END;
GO

CREATE FUNCTION Sales.fn_CalculateDiscount (
    @OriginalPrice DECIMAL(12,2),
    @DiscountPercent DECIMAL(5,2)
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @DiscountAmount DECIMAL(12,2) = 0.00;
    
    IF @OriginalPrice IS NULL OR @DiscountPercent IS NULL RETURN 0.00;
    
    -- Enforce discount range bounds
    IF @DiscountPercent < 0.00 OR @DiscountPercent > 100.00 RETURN 0.00;
    
    SET @DiscountAmount = @OriginalPrice * (@DiscountPercent / 100.00);
    
    RETURN CAST(@DiscountAmount AS DECIMAL(12,2));
END;
GO

-- ----------------------------------------------------------------------------
-- 2. FUNCTION: Sales.fn_CalculateOrderTotal
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Sales.fn_CalculateOrderTotal', 'FN') IS NOT NULL
BEGIN
    DROP FUNCTION Sales.fn_CalculateOrderTotal;
END;
GO

CREATE FUNCTION Sales.fn_CalculateOrderTotal (
    @OrderID INT
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @LineTotalSum DECIMAL(12,2) = 0.00;
    DECLARE @Tax DECIMAL(12,2) = 0.00;
    DECLARE @Shipping DECIMAL(12,2) = 0.00;
    DECLARE @GrandTotal DECIMAL(12,2) = 0.00;

    -- Calculate the net sum of all lines (UnitPrice * Qty - Discount Value)
    SELECT @LineTotalSum = SUM(
        (Quantity * UnitPrice) - Sales.fn_CalculateDiscount(UnitPrice, Discount) * Quantity
    )
    FROM Sales.OrderItems
    WHERE OrderID = @OrderID;

    -- Fetch Order Header Tax and Shipping Costs
    SELECT 
        @Tax = TaxAmount,
        @Shipping = ShippingCost
    FROM Sales.Orders
    WHERE OrderID = @OrderID;

    -- Compute cumulative total
    SET @GrandTotal = COALESCE(@LineTotalSum, 0.00) + COALESCE(@Tax, 0.00) + COALESCE(@Shipping, 0.00);

    RETURN CAST(@GrandTotal AS DECIMAL(12,2));
END;
GO

-- ----------------------------------------------------------------------------
-- 3. FUNCTION: Sales.fn_CustomerLifetimeValue
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Sales.fn_CustomerLifetimeValue', 'FN') IS NOT NULL
BEGIN
    DROP FUNCTION Sales.fn_CustomerLifetimeValue;
END;
GO

CREATE FUNCTION Sales.fn_CustomerLifetimeValue (
    @CustomerID INT
)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @CLV DECIMAL(18,2) = 0.00;

    -- Aggregate totals from completed and successfully processed orders only
    SELECT @CLV = SUM(o.TotalAmount)
    FROM Sales.Orders o
    INNER JOIN Sales.Payments p ON o.OrderID = p.OrderID
    WHERE 
        o.CustomerID = @CustomerID 
        AND p.PaymentStatus = 'Success' 
        AND o.OrderStatus NOT IN ('Cancelled', 'Refunded');

    RETURN COALESCE(@CLV, 0.00);
END;
GO

-- ----------------------------------------------------------------------------
-- 4. FUNCTION: Catalog.fn_StockAvailability
-- ----------------------------------------------------------------------------
IF OBJECT_ID('Catalog.fn_StockAvailability', 'FN') IS NOT NULL
BEGIN
    DROP FUNCTION Catalog.fn_StockAvailability;
END;
GO

CREATE FUNCTION Catalog.fn_StockAvailability (
    @ProductID INT,
    @RequestedQuantity INT
)
RETURNS BIT
AS
BEGIN
    DECLARE @IsAvailable BIT = 0;
    DECLARE @CurrentStock INT = 0;

    -- Retrieve current physical stock levels
    SELECT @CurrentStock = StockLevel
    FROM Catalog.Inventory
    WHERE ProductID = @ProductID;

    -- Compare against request
    IF @CurrentStock >= @RequestedQuantity AND @RequestedQuantity > 0
    BEGIN
        SET @IsAvailable = 1;
    END

    RETURN @IsAvailable;
END;
GO

PRINT 'User-Defined Functions created successfully!';
GO
