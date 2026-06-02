-- ============================================================================
-- PROJECT: SmartMart
-- DESCRIPTION: Database Table Creation Scripts (DDL)
-- TARGET ENGINE: SQL Server 2014
-- FILE: create_tables.sql
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. SCHEMA DEFINITIONS
-- ----------------------------------------------------------------------------

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'Security')
BEGIN
    EXEC('CREATE SCHEMA Security');
END
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'Catalog')
BEGIN
    EXEC('CREATE SCHEMA Catalog');
END
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'Sales')
BEGIN
    EXEC('CREATE SCHEMA Sales');
END
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'Audit')
BEGIN
    EXEC('CREATE SCHEMA Audit');
END
GO

-- ----------------------------------------------------------------------------
-- 2. TABLES: SECURITY SCHEMA
-- ----------------------------------------------------------------------------

CREATE TABLE Security.Roles (
    RoleID INT IDENTITY(1,1) NOT NULL,
    RoleName VARCHAR(50) NOT NULL,
    Description VARCHAR(255) NULL,
    CONSTRAINT PK_Roles PRIMARY KEY CLUSTERED (RoleID),
    CONSTRAINT UQ_Roles_RoleName UNIQUE (RoleName),
    CONSTRAINT CK_Roles_RoleName CHECK (RoleName IN ('Customer', 'Seller', 'Manager', 'DBA'))
);
GO

CREATE TABLE Security.Users (
    UserID INT IDENTITY(1,1) NOT NULL,
    Username VARCHAR(50) NOT NULL,
    Email VARCHAR(100) NOT NULL,
    PasswordHash VARCHAR(256) NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_Users PRIMARY KEY CLUSTERED (UserID),
    CONSTRAINT UQ_Users_Username UNIQUE (Username),
    CONSTRAINT UQ_Users_Email UNIQUE (Email),
    CONSTRAINT CK_Users_Email CHECK (Email LIKE '%_@__%.__%')
);
GO

CREATE TABLE Security.UserRoles (
    UserID INT NOT NULL,
    RoleID INT NOT NULL,
    CONSTRAINT PK_UserRoles PRIMARY KEY CLUSTERED (UserID, RoleID),
    CONSTRAINT FK_UserRoles_Users FOREIGN KEY (UserID) 
        REFERENCES Security.Users (UserID) ON DELETE CASCADE,
    CONSTRAINT FK_UserRoles_Roles FOREIGN KEY (RoleID) 
        REFERENCES Security.Roles (RoleID) ON DELETE CASCADE
);
GO

-- ----------------------------------------------------------------------------
-- 3. TABLES: CATALOG SCHEMA
-- ----------------------------------------------------------------------------

CREATE TABLE Catalog.Categories (
    CategoryID INT IDENTITY(1,1) NOT NULL,
    CategoryName VARCHAR(100) NOT NULL,
    ParentCategoryID INT NULL,
    CONSTRAINT PK_Categories PRIMARY KEY CLUSTERED (CategoryID),
    CONSTRAINT UQ_Categories_CategoryName UNIQUE (CategoryName),
    CONSTRAINT FK_Categories_Parent FOREIGN KEY (ParentCategoryID) 
        REFERENCES Catalog.Categories (CategoryID) ON DELETE NO ACTION
);
GO

CREATE TABLE Catalog.Products (
    ProductID INT IDENTITY(1,1) NOT NULL,
    CategoryID INT NOT NULL,
    ProductName NVARCHAR(150) NOT NULL,
    SKU VARCHAR(50) NOT NULL,
    Price DECIMAL(12,2) NOT NULL,
    DiscountPrice DECIMAL(12,2) NULL,
    Description NVARCHAR(MAX) NULL,
    JSONAttributes VARCHAR(MAX) NULL,
    IsDiscontinued BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_Products PRIMARY KEY CLUSTERED (ProductID),
    CONSTRAINT UQ_Products_SKU UNIQUE (SKU),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID) 
        REFERENCES Catalog.Categories (CategoryID) ON DELETE NO ACTION,
    CONSTRAINT CK_Products_Price CHECK (Price > 0),
    CONSTRAINT CK_Products_DiscountPrice CHECK (DiscountPrice IS NULL OR (DiscountPrice >= 0 AND DiscountPrice < Price)),
    -- Basic JSON validation utilizing SQL Server 2014 string checks
    CONSTRAINT CK_Products_JSONAttributes CHECK (
        JSONAttributes IS NULL OR 
        (LEFT(LTRIM(JSONAttributes), 1) IN ('{', '[') AND RIGHT(RTRIM(JSONAttributes), 1) IN ('}', ']'))
    )
);
GO

CREATE TABLE Catalog.Inventory (
    InventoryID INT IDENTITY(1,1) NOT NULL,
    ProductID INT NOT NULL,
    StockLevel INT NOT NULL DEFAULT 0,
    ReorderPoint INT NOT NULL DEFAULT 10,
    WarehouseLocation VARCHAR(50) NOT NULL,
    LastUpdatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_Inventory PRIMARY KEY CLUSTERED (InventoryID),
    CONSTRAINT UQ_Inventory_ProductID UNIQUE (ProductID),
    CONSTRAINT FK_Inventory_Products FOREIGN KEY (ProductID) 
        REFERENCES Catalog.Products (ProductID) ON DELETE CASCADE,
    CONSTRAINT CK_Inventory_StockLevel CHECK (StockLevel >= 0),
    CONSTRAINT CK_Inventory_ReorderPoint CHECK (ReorderPoint >= 0)
);
GO

-- ----------------------------------------------------------------------------
-- 4. TABLES: SALES SCHEMA
-- ----------------------------------------------------------------------------

CREATE TABLE Sales.Customers (
    CustomerID INT IDENTITY(1,1) NOT NULL,
    UserID INT NOT NULL,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Phone VARCHAR(20) NULL,
    BillingAddress NVARCHAR(500) NOT NULL,
    ShippingAddress NVARCHAR(500) NOT NULL,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_Customers PRIMARY KEY CLUSTERED (CustomerID),
    CONSTRAINT UQ_Customers_UserID UNIQUE (UserID),
    CONSTRAINT FK_Customers_Users FOREIGN KEY (UserID) 
        REFERENCES Security.Users (UserID) ON DELETE NO ACTION,
    CONSTRAINT CK_Customers_Phone CHECK (Phone IS NULL OR Phone LIKE '[0-9]%')
);
GO

CREATE TABLE Sales.Orders (
    OrderID INT IDENTITY(1,1) NOT NULL,
    CustomerID INT NOT NULL,
    OrderDate DATETIME NOT NULL DEFAULT GETDATE(),
    OrderStatus VARCHAR(20) NOT NULL DEFAULT 'Pending',
    SubTotal DECIMAL(12,2) NOT NULL,
    TaxAmount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    ShippingCost DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    -- Computed column for TotalAmount enforcing integrity
    TotalAmount AS (SubTotal + TaxAmount + ShippingCost) PERSISTED,
    CONSTRAINT PK_Orders PRIMARY KEY CLUSTERED (OrderID),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID) 
        REFERENCES Sales.Customers (CustomerID) ON DELETE NO ACTION,
    CONSTRAINT CK_Orders_OrderStatus CHECK (OrderStatus IN ('Pending', 'Processing', 'Paid', 'Shipped', 'Cancelled', 'Refunded')),
    CONSTRAINT CK_Orders_SubTotal CHECK (SubTotal >= 0),
    CONSTRAINT CK_Orders_TaxAmount CHECK (TaxAmount >= 0),
    CONSTRAINT CK_Orders_ShippingCost CHECK (ShippingCost >= 0)
);
GO

CREATE TABLE Sales.OrderItems (
    OrderItemID INT IDENTITY(1,1) NOT NULL,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(12,2) NOT NULL,
    Discount DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT PK_OrderItems PRIMARY KEY CLUSTERED (OrderItemID),
    CONSTRAINT UQ_OrderItems_OrderProduct UNIQUE (OrderID, ProductID),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderID) 
        REFERENCES Sales.Orders (OrderID) ON DELETE CASCADE,
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductID) 
        REFERENCES Catalog.Products (ProductID) ON DELETE NO ACTION,
    CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_OrderItems_UnitPrice CHECK (UnitPrice >= 0),
    CONSTRAINT CK_OrderItems_Discount CHECK (Discount BETWEEN 0.00 AND 100.00)
);
GO

CREATE TABLE Sales.Payments (
    PaymentID INT IDENTITY(1,1) NOT NULL,
    OrderID INT NOT NULL,
    PaymentMethod VARCHAR(50) NOT NULL,
    TransactionReference VARCHAR(100) NOT NULL,
    AmountPaid DECIMAL(12,2) NOT NULL,
    PaymentStatus VARCHAR(20) NOT NULL,
    PaymentDate DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_Payments PRIMARY KEY CLUSTERED (PaymentID),
    CONSTRAINT UQ_Payments_OrderID UNIQUE (OrderID),
    CONSTRAINT UQ_Payments_TransactionReference UNIQUE (TransactionReference),
    CONSTRAINT FK_Payments_Orders FOREIGN KEY (OrderID) 
        REFERENCES Sales.Orders (OrderID) ON DELETE NO ACTION,
    CONSTRAINT CK_Payments_PaymentMethod CHECK (PaymentMethod IN ('CreditCard', 'PayPal', 'BankTransfer', 'Crypto')),
    CONSTRAINT CK_Payments_AmountPaid CHECK (AmountPaid > 0),
    CONSTRAINT CK_Payments_PaymentStatus CHECK (PaymentStatus IN ('Pending', 'Success', 'Failed'))
);
GO

CREATE TABLE Sales.Reviews (
    ReviewID INT IDENTITY(1,1) NOT NULL,
    CustomerID INT NOT NULL,
    ProductID INT NOT NULL,
    Rating TINYINT NOT NULL,
    Comment NVARCHAR(1000) NULL,
    ReviewDate DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_Reviews PRIMARY KEY CLUSTERED (ReviewID),
    CONSTRAINT UQ_Reviews_CustomerProduct UNIQUE (CustomerID, ProductID),
    CONSTRAINT FK_Reviews_Customers FOREIGN KEY (CustomerID) 
        REFERENCES Sales.Customers (CustomerID) ON DELETE CASCADE,
    CONSTRAINT FK_Reviews_Products FOREIGN KEY (ProductID) 
        REFERENCES Catalog.Products (ProductID) ON DELETE CASCADE,
    CONSTRAINT CK_Reviews_Rating CHECK (Rating BETWEEN 1 AND 5)
);
GO

CREATE TABLE Sales.ShoppingCarts (
    CartID INT IDENTITY(1,1) NOT NULL,
    CustomerID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    AddedAt DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_ShoppingCarts PRIMARY KEY CLUSTERED (CartID),
    CONSTRAINT UQ_ShoppingCarts_CustomerProduct UNIQUE (CustomerID, ProductID),
    CONSTRAINT FK_ShoppingCarts_Customers FOREIGN KEY (CustomerID) 
        REFERENCES Sales.Customers (CustomerID) ON DELETE CASCADE,
    CONSTRAINT FK_ShoppingCarts_Products FOREIGN KEY (ProductID) 
        REFERENCES Catalog.Products (ProductID) ON DELETE CASCADE,
    CONSTRAINT CK_ShoppingCarts_Quantity CHECK (Quantity > 0)
);
GO

-- ----------------------------------------------------------------------------
-- 5. TABLES: AUDIT SCHEMA
-- ----------------------------------------------------------------------------

CREATE TABLE Audit.AuditLogs (
    LogID BIGINT IDENTITY(1,1) NOT NULL,
    LogSeverity VARCHAR(10) NOT NULL,
    UserID INT NULL,
    ActionPerformed VARCHAR(100) NOT NULL,
    AffectedTable VARCHAR(100) NOT NULL,
    AffectedRecordID INT NULL,
    LogMessage NVARCHAR(MAX) NOT NULL,
    LoggedAt DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_AuditLogs PRIMARY KEY CLUSTERED (LogID),
    CONSTRAINT FK_AuditLogs_Users FOREIGN KEY (UserID) 
        REFERENCES Security.Users (UserID) ON DELETE SET NULL,
    CONSTRAINT CK_AuditLogs_LogSeverity CHECK (LogSeverity IN ('INFO', 'WARN', 'ERROR', 'FATAL'))
);
GO
