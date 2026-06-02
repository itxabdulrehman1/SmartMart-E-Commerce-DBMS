-- ============================================================================
-- PROJECT: SmartMart
-- DESCRIPTION: Database Table Creation Script for Shopping Carts Table
-- TARGET ENGINE: SQL Server 2014
-- FILE: create_cart_table.sql
-- ============================================================================

USE SmartMart;
GO

IF OBJECT_ID('Sales.ShoppingCarts', 'U') IS NOT NULL
    DROP TABLE Sales.ShoppingCarts;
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

PRINT 'Created Table: Sales.ShoppingCarts';
GO
