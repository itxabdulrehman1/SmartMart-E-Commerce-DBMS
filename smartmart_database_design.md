# Database Design: SmartMart
## Advanced Database Management Systems (ADBMS) Normalized Schema Specification

This document details the normalized relational database design for **SmartMart**, ensuring a **Third Normal Form (3NF)** structure to prevent data redundancy and anomalies under high transactional concurrency (OLTP).

---

## 1. Schema Overview & Third Normal Form (3NF) Compliance

To meet 3NF criteria:
*   **First Normal Form (1NF)**: Every cell contains atomic (indivisible) values. Multi-valued elements (e.g., order item lists or multiple roles per user) are normalized into child tables (`OrderItems`, `UserRoles`).
*   **Second Normal Form (2NF)**: The schema is in 1NF and all non-key columns depend on the entire primary key. In tables with composite primary keys (like `Security.UserRoles`), there are no partial dependencies.
*   **Third Normal Form (3NF)**: The schema is in 2NF and all non-key columns depend *only* on the primary key (no transitive dependencies). For example, rather than storing customer demographic fields directly in the `Orders` table, orders reference a `CustomerID` foreign key, which relates to a single `Customers` profile row.

Tables are categorized into four logical database schemas:
1.  **`Security`**: Manages credentials, roles, and session access.
2.  **`Catalog`**: Manages product records, hierarchies, and current physical stock.
3.  **`Sales`**: Manages transactional paths including profiles, orders, items, payments, and reviews.
4.  **`Audit`**: Tracks system activities and inventory fluctuations.

---

## 2. Entity Attribute Specifications (SQL Server 2014 Compatible)

### Schema: `Security`

#### 1. Table: `Security.Roles`
Represents the security groups defining system access.
*   `RoleID` (`INT`, Primary Key, `IDENTITY(1,1)`): Auto-incremented identifier.
*   `RoleName` (`VARCHAR(50)`, Unique, `NOT NULL`): Group name.
    *   *Constraint*: `CHECK (RoleName IN ('Customer', 'Seller', 'Manager', 'DBA'))`
*   `Description` (`VARCHAR(255)`, `NULL`): Brief explanation of permissions.

#### 2. Table: `Security.Users`
Core credentials needed for logging into the platform.
*   `UserID` (`INT`, Primary Key, `IDENTITY(1,1)`): Auto-incremented identifier.
*   `Username` (`VARCHAR(50)`, Unique, `NOT NULL`): System login name.
*   `Email` (`VARCHAR(100)`, Unique, `NOT NULL`): Primary contact email.
    *   *Constraint*: `CHECK (Email LIKE '%_@__%.__%')` (Validates basic email structure)
*   `PasswordHash` (`VARCHAR(256)`, `NOT NULL`): SHA-256 password hash.
*   `IsActive` (`BIT`, `NOT NULL`, `DEFAULT 1`): Flag for account status (1 = Active, 0 = Suspended).
*   `CreatedAt` (`DATETIME`, `NOT NULL`, `DEFAULT GETDATE()`): Registration timestamp.

#### 3. Table: `Security.UserRoles`
Mapping table resolving the Many-to-Many relationship between Users and Roles.
*   `UserID` (`INT`, Foreign Key, `NOT NULL`): References `Security.Users(UserID)`.
*   `RoleID` (`INT`, Foreign Key, `NOT NULL`): References `Security.Roles(RoleID)`.
*   *Key Rules*:
    *   `Composite Primary Key` (`UserID`, `RoleID`)
    *   `ON DELETE CASCADE` applied to both foreign keys.

---

### Schema: `Sales`

#### 4. Table: `Sales.Customers`
Detailed demographic profiles linked to user accounts.
*   `CustomerID` (`INT`, Primary Key, `IDENTITY(1,1)`): Unique profile identifier.
*   `UserID` (`INT`, Foreign Key, Unique, `NOT NULL`): References `Security.Users(UserID)`.
    *   *Constraint*: Unique constraint enforces a **1:1 relationship** between a Login User and their Customer profile.
*   `FirstName` (`NVARCHAR(50)`, `NOT NULL`): Customer's first name.
*   `LastName` (`NVARCHAR(50)`, `NOT NULL`): Customer's last name.
*   `Phone` (`VARCHAR(20)`, `NULL`): Phone number.
    *   *Constraint*: `CHECK (Phone LIKE '[0-9]%')` (Requires starting with numeric characters)
*   `BillingAddress` (`NVARCHAR(500)`, `NOT NULL`): Address for payment billing.
*   `ShippingAddress` (`NVARCHAR(500)`, `NOT NULL`): Address for product delivery.
*   `CreatedAt` (`DATETIME`, `NOT NULL`, `DEFAULT GETDATE()`): Creation timestamp.

#### 5. Table: `Sales.Orders`
Header details for customer transactions.
*   `OrderID` (`INT`, Primary Key, `IDENTITY(1,1)`): Unique order identifier.
*   `CustomerID` (`INT`, Foreign Key, `NOT NULL`): References `Sales.Customers(CustomerID)`.
*   `OrderDate` (`DATETIME`, `NOT NULL`, `DEFAULT GETDATE()`): Checkout timestamp.
*   `OrderStatus` (`VARCHAR(20)`, `NOT NULL`, `DEFAULT 'Pending'`): Processing state.
    *   *Constraint*: `CHECK (OrderStatus IN ('Pending', 'Processing', 'Paid', 'Shipped', 'Cancelled', 'Refunded'))`
*   `SubTotal` (`DECIMAL(12,2)`, `NOT NULL`): Sum of order item totals before tax and shipping.
    *   *Constraint*: `CHECK (SubTotal >= 0)`
*   `TaxAmount` (`DECIMAL(12,2)`, `NOT NULL`, `DEFAULT 0.00`): Computed sales tax.
    *   *Constraint*: `CHECK (TaxAmount >= 0)`
*   `ShippingCost` (`DECIMAL(12,2)`, `NOT NULL`, `DEFAULT 0.00`): Cost of delivery.
    *   *Constraint*: `CHECK (ShippingCost >= 0)`
*   `TotalAmount` (`DECIMAL(12,2)`, `NOT NULL`): Grand total (`SubTotal + TaxAmount + ShippingCost`).
    *   *Constraint*: Verified via CHECK or computed column: `TotalAmount AS (SubTotal + TaxAmount + ShippingCost)`

#### 6. Table: `Sales.OrderItems`
Line items detailing individual products purchased in an order.
*   `OrderItemID` (`INT`, Primary Key, `IDENTITY(1,1)`): Unique line item identifier.
*   `OrderID` (`INT`, Foreign Key, `NOT NULL`): References `Sales.Orders(OrderID)`.
*   `ProductID` (`INT`, Foreign Key, `NOT NULL`): References `Catalog.Products(ProductID)`.
*   `Quantity` (`INT`, `NOT NULL`): Count of product purchased.
    *   *Constraint*: `CHECK (Quantity > 0)`
*   `UnitPrice` (`DECIMAL(12,2)`, `NOT NULL`): Selling price at time of purchase.
    *   *Constraint*: `CHECK (UnitPrice >= 0)`
*   `Discount` (`DECIMAL(5,2)`, `NOT NULL`, `DEFAULT 0.00`): Item discount rate percentage.
    *   *Constraint*: `CHECK (Discount BETWEEN 0.00 AND 100.00)`
*   *Constraint*: `UNIQUE (OrderID, ProductID)` (Prevents duplicate lines for the same product inside a single order).

#### 7. Table: `Sales.Payments`
Transactional receipts issued for paid orders.
*   `PaymentID` (`INT`, Primary Key, `IDENTITY(1,1)`): Unique receipt identifier.
*   `OrderID` (`INT`, Foreign Key, Unique, `NOT NULL`): References `Sales.Orders(OrderID)`.
    *   *Constraint*: Unique constraint enforces a **1:1 relationship** between a successful payment and a sales order.
*   `PaymentMethod` (`VARCHAR(50)`, `NOT NULL`): Method of transaction.
    *   *Constraint*: `CHECK (PaymentMethod IN ('CreditCard', 'PayPal', 'BankTransfer', 'Crypto'))`
*   `TransactionReference` (`VARCHAR(100)`, Unique, `NOT NULL`): Remote gateway reference code.
*   `AmountPaid` (`DECIMAL(12,2)`, `NOT NULL`): Transacted value.
    *   *Constraint*: `CHECK (AmountPaid > 0)`
*   `PaymentStatus` (`VARCHAR(20)`, `NOT NULL`): Payment execution outcome.
    *   *Constraint*: `CHECK (PaymentStatus IN ('Pending', 'Success', 'Failed'))`
*   `PaymentDate` (`DATETIME`, `NOT NULL`, `DEFAULT GETDATE()`): Timestamp of payment.

#### 8. Table: `Sales.Reviews`
Product reviews submitted by verified customers.
*   `ReviewID` (`INT`, Primary Key, `IDENTITY(1,1)`): Unique review identifier.
*   `CustomerID` (`INT`, Foreign Key, `NOT NULL`): References `Sales.Customers(CustomerID)`.
*   `ProductID` (`INT`, Foreign Key, `NOT NULL`): References `Catalog.Products(ProductID)`.
*   `Rating` (`TINYINT`, `NOT NULL`): Stars awarded to the product.
    *   *Constraint*: `CHECK (Rating BETWEEN 1 AND 5)`
*   `Comment` (`NVARCHAR(1000)`, `NULL`): Written feedback text.
*   `ReviewDate` (`DATETIME`, `NOT NULL`, `DEFAULT GETDATE()`): Submission timestamp.
*   *Constraint*: `UNIQUE (CustomerID, ProductID)` (Restricts customers to a single review per product).

---

### Schema: `Catalog`

#### 9. Table: `Catalog.Categories`
Hierarchical structure for product categories.
*   `CategoryID` (`INT`, Primary Key, `IDENTITY(1,1)`): Unique category identifier.
*   `CategoryName` (`VARCHAR(100)`, Unique, `NOT NULL`): Display name.
*   `ParentCategoryID` (`INT`, Foreign Key, `NULL`): Self-referencing column pointing to `Catalog.Categories(CategoryID)`.
    *   *Behavior*: If parent is deleted, subcategories set this parent reference to NULL (`ON DELETE SET NULL`).

#### 10. Table: `Catalog.Products`
Goods offered for sale.
*   `ProductID` (`INT`, Primary Key, `IDENTITY(1,1)`): Unique product identifier.
*   `CategoryID` (`INT`, Foreign Key, `NOT NULL`): References `Catalog.Categories(CategoryID)`.
*   `ProductName` (`NVARCHAR(150)`, `NOT NULL`): Public label.
*   `SKU` (`VARCHAR(50)`, Unique, `NOT NULL`): Internal stock keeping unit code.
*   `Price` (`DECIMAL(12,2)`, `NOT NULL`): Listed product price.
    *   *Constraint*: `CHECK (Price > 0)`
*   `DiscountPrice` (`DECIMAL(12,2)`, `NULL`): Sale price.
    *   *Constraint*: `CHECK (DiscountPrice IS NULL OR (DiscountPrice >= 0 AND DiscountPrice < Price))`
*   `Description` (`NVARCHAR(MAX)`, `NULL`): Text details.
*   `JSONAttributes` (`VARCHAR(MAX)`, `NULL`): E-commerce product attributes stored as a validated JSON string.
*   `IsDiscontinued` (`BIT`, `NOT NULL`, `DEFAULT 0`): Status flag (1 = Discontinued, 0 = Active).
*   `CreatedAt` (`DATETIME`, `NOT NULL`, `DEFAULT GETDATE()`): Registration timestamp.

#### 11. Table: `Catalog.Inventory`
Product quantities on hand.
*   `InventoryID` (`INT`, Primary Key, `IDENTITY(1,1)`): Unique inventory location record.
*   `ProductID` (`INT`, Foreign Key, Unique, `NOT NULL`): References `Catalog.Products(ProductID)`.
    *   *Constraint*: Unique constraint enforces a **1:1 relationship** between a Product and its stock tracker.
*   `StockLevel` (`INT`, `NOT NULL`, `DEFAULT 0`): Quantity on hand.
    *   *Constraint*: `CHECK (StockLevel >= 0)`
*   `ReorderPoint` (`INT`, `NOT NULL`, `DEFAULT 10`): Threshold triggering purchase requests.
    *   *Constraint*: `CHECK (ReorderPoint >= 0)`
*   `WarehouseLocation` (`VARCHAR(50)`, `NOT NULL`): Placement grid identifier (e.g. 'Aisle-4-Shelf-B').
*   `LastUpdatedAt` (`DATETIME`, `NOT NULL`, `DEFAULT GETDATE()`): Update timestamp.

---

### Schema: `Audit`

#### 12. Table: `Audit.AuditLogs`
System logging table tracking administrative adjustments and security events.
*   `LogID` (`BIGINT`, Primary Key, `IDENTITY(1,1)`): Unique log identifier.
*   `LogSeverity` (`VARCHAR(10)`, `NOT NULL`): Logging priority level.
    *   *Constraint*: `CHECK (LogSeverity IN ('INFO', 'WARN', 'ERROR', 'FATAL'))`
*   `UserID` (`INT`, Foreign Key, `NULL`): References `Security.Users(UserID)`.
    *   *Behavior*: If User is deleted, set referencing log fields to NULL (`ON DELETE SET NULL`) to retain history.
*   `ActionPerformed` (`VARCHAR(100)`, `NOT NULL`): Actions tracked (e.g., 'INSERT', 'UPDATE', 'DELETE', 'AUTH_FAILURE').
*   `AffectedTable` (`VARCHAR(100)`, `NOT NULL`): Targeted table name.
*   `AffectedRecordID` (`INT`, `NULL`): Target table record Primary Key.
*   `LogMessage` (`NVARCHAR(MAX)`, `NOT NULL`): Text detailing event status.
*   `LoggedAt` (`DATETIME`, `NOT NULL`, `DEFAULT GETDATE()`): Timestamp of event.

---

## 3. Schema Relationships & Cardinality Details

| Source Entity | Target Entity | Relationship Type | Cardinality | Delete / Update Rules | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Security.Users` | `Security.UserRoles` | One-to-Many | 1 : 0..* | `ON DELETE CASCADE` | Standard user role mappings. |
| `Security.Roles` | `Security.UserRoles` | One-to-Many | 1 : 0..* | `ON DELETE CASCADE` | Standard group assignment maps. |
| `Security.Users` | `Sales.Customers` | One-to-One | 1 : 1 | `ON DELETE NO ACTION` | A login profile maps to exactly one customer identity. |
| `Sales.Customers` | `Sales.Orders` | One-to-Many | 1 : 0..* | `ON DELETE NO ACTION` | Customers place orders. Deletions are restricted if orders exist. |
| `Sales.Orders` | `Sales.OrderItems` | One-to-Many | 1 : 1..* | `ON DELETE CASCADE` | Order headers link to line items. Purging headers drops lines. |
| `Catalog.Products` | `Sales.OrderItems` | One-to-Many | 1 : 0..* | `ON DELETE NO ACTION` | Products map to order rows. Deletes blocked if referenced. |
| `Sales.Orders` | `Sales.Payments` | One-to-One | 1 : 0..1 | `ON DELETE NO ACTION` | Orders map to successful payments. |
| `Sales.Customers` | `Sales.Reviews` | One-to-Many | 1 : 0..* | `ON DELETE CASCADE` | Customers submit reviews. Deleting customers drops reviews. |
| `Catalog.Products` | `Sales.Reviews` | One-to-Many | 1 : 0..* | `ON DELETE CASCADE` | Reviews belong to products. Deleting products drops reviews. |
| `Catalog.Categories` | `Catalog.Categories` | One-to-Many | 0..1 : 0..* | `ON DELETE SET NULL` | Hierarchical category mapping. |
| `Catalog.Categories` | `Catalog.Products` | One-to-Many | 1 : 0..* | `ON DELETE NO ACTION` | Products map to categories. Deletion blocked if populated. |
| `Catalog.Products` | `Catalog.Inventory` | One-to-One | 1 : 1 | `ON DELETE CASCADE` | Products map to stock records. Deleting a product drops stock. |
| `Security.Users` | `Audit.AuditLogs` | One-to-Many | 0..1 : 0..* | `ON DELETE SET NULL` | Log items retain details even if users are removed. |

---

## 4. Entity Relationship Diagram (ERD) Description

The database relationships are structured around two central transactional flows: **User Access** and **Sales Processing**.

```mermaid
erDiagram
    %% Entities
    USERS ||--o{ USER_ROLES : "has"
    ROLES ||--o{ USER_ROLES : "assigns"
    USERS ||--|| CUSTOMERS : "profiles"
    CUSTOMERS ||--o{ ORDERS : "places"
    ORDERS ||--|| PAYMENTS : "billed-by"
    ORDERS ||--o{ ORDER_ITEMS : "details"
    PRODUCTS ||--o{ ORDER_ITEMS : "contains"
    CUSTOMERS ||--o{ REVIEWS : "writes"
    PRODUCTS ||--o{ REVIEWS : "rates"
    CATEGORIES ||--o{ PRODUCTS : "groups"
    CATEGORIES |o--o{ CATEGORIES : "parent"
    PRODUCTS ||--|| INVENTORY : "tracks"
    USERS |o--o{ AUDIT_LOGS : "triggers"

    %% Entity Attributes
    USERS {
        int UserID PK
        varchar Username UK
        varchar Email UK
        varchar PasswordHash
        bit IsActive
        datetime CreatedAt
    }
    ROLES {
        int RoleID PK
        varchar RoleName UK
        varchar Description
    }
    USER_ROLES {
        int UserID PK, FK
        int RoleID PK, FK
    }
    CUSTOMERS {
        int CustomerID PK
        int UserID FK, UK
        nvarchar FirstName
        nvarchar LastName
        varchar Phone
        nvarchar BillingAddress
        nvarchar ShippingAddress
        datetime CreatedAt
    }
    ORDERS {
        int OrderID PK
        int CustomerID FK
        datetime OrderDate
        varchar OrderStatus
        decimal SubTotal
        decimal TaxAmount
        decimal ShippingCost
        decimal TotalAmount
    }
    ORDER_ITEMS {
        int OrderItemID PK
        int OrderID FK
        int ProductID FK
        int Quantity
        decimal UnitPrice
        decimal Discount
    }
    PAYMENTS {
        int PaymentID PK
        int OrderID FK, UK
        varchar PaymentMethod
        varchar TransactionReference UK
        decimal AmountPaid
        varchar PaymentStatus
        datetime PaymentDate
    }
    REVIEWS {
        int ReviewID PK
        int CustomerID FK
        int ProductID FK
        tinyint Rating
        nvarchar Comment
        datetime ReviewDate
    }
    PRODUCTS {
        int ProductID PK
        int CategoryID FK
        nvarchar ProductName
        varchar SKU UK
        decimal Price
        decimal DiscountPrice
        nvarchar Description
        varchar JSONAttributes
        bit IsDiscontinued
        datetime CreatedAt
    }
    CATEGORIES {
        int CategoryID PK
        varchar CategoryName UK
        int ParentCategoryID FK
    }
    INVENTORY {
        int InventoryID PK
        int ProductID FK, UK
        int StockLevel
        int ReorderPoint
        varchar WarehouseLocation
        datetime LastUpdatedAt
    }
    AUDIT_LOGS {
        bigint LogID PK
        varchar LogSeverity
        int UserID FK
        varchar ActionPerformed
        varchar AffectedTable
        int AffectedRecordID
        nvarchar LogMessage
        datetime LoggedAt
    }
```

### ERD Visual Flow Analysis
1.  **Identity Core**: `Users` acts as the root authentication system. Users link to database security roles through `UserRoles` and link to personal credentials through a strict 1-to-1 relationship with `Customers`.
2.  **Product Catalog**: `Categories` form a self-referencing hierarchy. Categories contain multiple `Products`, and each product connects to exactly one `Inventory` tracker.
3.  **Sales Cycle**: A customer initiates the transaction flow by placing an `Order`. An order is composed of multiple `OrderItems` representing specific `Products`. Once paid, the order is locked by a single successful record in `Payments`.
4.  **Feedback & Auditing**: A customer provides feedback on products through `Reviews` (validated by unique limits preventing duplicate submissions). Internal interactions, exception states, and security operations write entries to `AuditLogs`.
