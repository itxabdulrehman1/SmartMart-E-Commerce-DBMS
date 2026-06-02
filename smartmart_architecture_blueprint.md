# Technical Blueprint: SmartMart
## Advanced Database Management Systems (ADBMS) Architecture Blueprint

This blueprint outlines the complete system design and database architecture for **SmartMart**, an advanced e-commerce platform demonstrating OLTP transaction management, OLAP warehousing, and SQL Server 2014 database engineering principles.

---

## 1. System Architecture Design

SmartMart uses a hybrid architecture separating high-concurrency transactional processing (**OLTP**) from analytical warehousing (**OLAP**). This separation ensures that complex analytical queries do not degrade transactional performance.

```mermaid
graph TD
    %% Frontend/Backend
    subgraph Frontend [Client Tier]
        ReactClient[React + Vite App]
        BootstrapUI[Bootstrap UI / Dashboards]
    end

    subgraph Application_Tier [Application Tier]
        ExpressAPI[Express.js API Server]
        NodeEngine[Node.js Engine]
        SQLClient[Tedious / mssql Driver]
    end

    %% OLTP Database
    subgraph OLTP_Database [OLTP Tier - SQL Server 2014]
        OLTP_Tables[(OLTP DB: smartmart_oltp)]
        OLTP_SP[Stored Procedures / Triggers]
        OLTP_Indexes[Clustered / Non-Clustered Indexes]
    end

    %% ETL System
    subgraph ETL_Pipeline [ETL Pipeline]
        ETL_Script[Node.js ETL Job]
        Staging_Tables[(Staging DB / Tables)]
    end

    %% OLAP Database
    subgraph OLAP_Database [OLAP Tier - SQL Server 2014]
        DWH[(Data Warehouse: smartmart_dwh)]
        StarSchema[Star / Snowflake Schemas]
        OLAP_Cubes[Data Cubes / Analytical Views]
    end

    %% Data Flow
    ReactClient -->|HTTP Requests| ExpressAPI
    ExpressAPI -->|Express middleware & queries| NodeEngine
    NodeEngine -->|mssql pool connections| OLTP_Tables
    OLTP_SP -->|Enforce business logic| OLTP_Tables
    
    %% ETL Data Flow
    OLTP_Tables -->|1. Extraction| ETL_Script
    ETL_Script -->|2. Transformation| Staging_Tables
    Staging_Tables -->|3. Loading| DWH
    DWH -->|4. Multi-dimensional Analysis| OLAP_Cubes
    OLAP_Cubes -->|Aggregated Reports| ExpressAPI
```

### Architectural Highlights
*   **OLTP Database (`smartmart_oltp`)**: Focused on high write-throughput, 3NF normalization, strict transactional isolation (ACID), constraints, and microsecond latency.
*   **ETL Pipeline**: An automated, scheduling-capable Node.js worker that extracts delta records from the OLTP change tracking triggers, transforms them into dimensional formats, and loads them into the warehouse.
*   **OLAP Database (`smartmart_dwh`)**: Structured as a Star/Snowflake schema optimized for heavy read operations, denormalized dimensions, historical data tracking, and complex multi-dimensional aggregations.
*   **SQL Server 2014 Alignment**: Avoids features introduced in newer SQL Server editions (such as native JSON data types, row-level security policy syntax, and memory-optimized tables) in favor of 2014-compatible alternatives (e.g. `VARCHAR(MAX)` with XML or custom parser logic for JSON, view-based security wrappers, and traditional indexing).

---

## 2. System Modules Identification

The SmartMart platform is partitioned into distinct functional modules:

### A. Core OLTP Modules
1.  **Identity & Access Management (IAM) Module**: Handles user registration, authentication (JWT-based), and database-level role-based security.
2.  **Catalog & Inventory Module**: Manages categories, dynamic product catalog, inventory tracking, and warehouse shelf mappings.
3.  **Cart & Checkout Module**: High-concurrency operations handling cart adjustments, tax calculations, shipping quotes, and order validation.
4.  **Order Processing & Transaction Module**: Enforces strict transactional boundaries for order creation, stock reservation, and invoice generation.
5.  **Payment & Billing Module**: Simulates external payment gateway response logging and records local transactional states.
6.  **Audit & Compliance Module**: Logs security events, schema updates, data modifications, and transactional rollbacks.

### B. Analytical & Data Warehousing (OLAP) Modules
1.  **ETL Orchestration Module**: Manages staging tables, handles CDC (Change Data Capture) via triggers, and runs bulk data loading.
2.  **Reporting & Analytical Engine**: Houses complex multi-dimensional queries, data cube representations, and time-series aggregation functions.

---

## 3. OLTP Database Schema Design

The OLTP schema is designed in **3rd Normal Form (3NF)** to eliminate redundancy and maintain database integrity under heavy write workloads.

### Entity Definitions & Schema Specifications

#### Schema: `Security`
Defines access control and authentication boundaries.

##### 1. Table: `Security.Users`
*   `UserID` (INT, Primary Key, IDENTITY): Unique identifier.
*   `Username` (VARCHAR(50), UNIQUE, NOT NULL): User sign-in name.
*   `Email` (VARCHAR(100), UNIQUE, NOT NULL): Email address.
*   `PasswordHash` (VARCHAR(256), NOT NULL): Secured password hash.
*   `IsActive` (BIT, NOT NULL, DEFAULT 1): Logical activation status.
*   `CreatedAt` (DATETIME, NOT NULL, DEFAULT GETDATE()): Audit timestamp.

##### 2. Table: `Security.Roles`
*   `RoleID` (INT, Primary Key, IDENTITY): Unique role identifier.
*   `RoleName` (VARCHAR(30), UNIQUE, NOT NULL): Name (e.g., 'Customer', 'Seller', 'Manager', 'DBA').
*   `Description` (VARCHAR(255), NULL): Description of permissions.

##### 3. Table: `Security.UserRoles`
*   `UserID` (INT, FK -> `Security.Users.UserID`, ON DELETE CASCADE): Composite PK Part 1.
*   `RoleID` (INT, FK -> `Security.Roles.RoleID`, ON DELETE CASCADE): Composite PK Part 2.
*   *Constraint*: Primary Key (`UserID`, `RoleID`).

#### Schema: `Catalog`
Handles inventory and catalog listings.

##### 4. Table: `Catalog.Categories`
*   `CategoryID` (INT, Primary Key, IDENTITY): Unique category identifier.
*   `CategoryName` (VARCHAR(100), NOT NULL): E.g., 'Electronics', 'Home & Kitchen'.
*   `ParentCategoryID` (INT, FK -> `Catalog.Categories.CategoryID`, NULL): Self-referencing link for hierarchical categories.

##### 5. Table: `Catalog.Products`
*   `ProductID` (INT, Primary Key, IDENTITY): Unique product identifier.
*   `CategoryID` (INT, FK -> `Catalog.Categories.CategoryID`, NOT NULL): Product classification.
*   `ProductName` (VARCHAR(150), NOT NULL): Catalog name.
*   `SKU` (VARCHAR(50), UNIQUE, NOT NULL): Stock keeping unit.
*   `Price` (DECIMAL(12,2), NOT NULL): Active retail price.
*   `DiscountPrice` (DECIMAL(12,2), NULL): Promotional price (validated by CHECK constraint).
*   `JSONAttributes` (VARCHAR(MAX), NULL): Semi-structured data (attributes, variant specifications) parsed via custom validation.
*   `IsDiscontinued` (BIT, NOT NULL, DEFAULT 0): Discontinued flag.
*   `CreatedAt` (DATETIME, NOT NULL, DEFAULT GETDATE()).
*   *Constraint*: `CHECK (Price > 0)`
*   *Constraint*: `CHECK (DiscountPrice IS NULL OR DiscountPrice >= 0 AND DiscountPrice < Price)`
*   *Constraint*: `CHECK (ISJSON(JSONAttributes) = 1)` — *Note: Since SQL Server 2014 does not feature a native `ISJSON` function, this constraint is implemented via a User-Defined Function (UDF) check described in the DB Implementation section.*

##### 6. Table: `Catalog.Inventory`
*   `InventoryID` (INT, Primary Key, IDENTITY): Unique stock location link.
*   `ProductID` (INT, FK -> `Catalog.Products.ProductID`, ON DELETE CASCADE): Target product.
*   `StockLevel` (INT, NOT NULL): Quantity on hand.
*   `ReorderPoint` (INT, NOT NULL, DEFAULT 10): Minimum stock indicator.
*   `WarehouseLocation` (VARCHAR(50), NOT NULL): Specific shelf/aisle code (e.g. 'Aisle 4B, Bin 12').
*   `LastUpdatedAt` (DATETIME, NOT NULL, DEFAULT GETDATE()): Traced by automated trigger.
*   *Constraint*: `CHECK (StockLevel >= 0)`
*   *Constraint*: `CHECK (ReorderPoint >= 0)`

#### Schema: `Sales`
Manages purchases, carts, and customer transactions.

##### 7. Table: `Sales.Orders`
*   `OrderID` (INT, Primary Key, IDENTITY): Unique invoice identifier.
*   `CustomerID` (INT, FK -> `Security.Users.UserID`, NOT NULL): Customer making purchase.
*   `OrderDate` (DATETIME, NOT NULL, DEFAULT GETDATE()): System transaction timestamp.
*   `OrderStatus` (VARCHAR(20), NOT NULL, DEFAULT 'Pending'): States: 'Pending', 'Processing', 'Paid', 'Shipped', 'Cancelled', 'Refunded'.
*   `SubTotal` (DECIMAL(12,2), NOT NULL): Sum of items before tax/shipping.
*   `TaxAmount` (DECIMAL(12,2), NOT NULL): Computed tax.
*   `ShippingCost` (DECIMAL(12,2), NOT NULL): Flat or calculated shipping fee.
*   `TotalAmount` (DECIMAL(12,2), NOT NULL): Final charged amount (`SubTotal + TaxAmount + ShippingCost`).
*   `ShippingAddress` (VARCHAR(500), NOT NULL): Complete delivery address.
*   *Constraint*: `CHECK (OrderStatus IN ('Pending', 'Processing', 'Paid', 'Shipped', 'Cancelled', 'Refunded'))`
*   *Constraint*: `CHECK (TotalAmount = SubTotal + TaxAmount + ShippingCost)`

##### 8. Table: `Sales.OrderDetails`
*   `OrderDetailID` (INT, Primary Key, IDENTITY): Individual line item key.
*   `OrderID` (INT, FK -> `Sales.Orders.OrderID`, ON DELETE CASCADE): Parent order header.
*   `ProductID` (INT, FK -> `Catalog.Products.ProductID`, NOT NULL): Purchased item.
*   `Quantity` (INT, NOT NULL): Quantity ordered.
*   `UnitPrice` (DECIMAL(12,2), NOT NULL): Historical purchase price.
*   `Discount` (DECIMAL(5,2), NOT NULL, DEFAULT 0.00): Percentage rate discount.
*   *Constraint*: `CHECK (Quantity > 0)`
*   *Constraint*: `CHECK (UnitPrice >= 0)`
*   *Constraint*: `CHECK (Discount BETWEEN 0.00 AND 100.00)`

##### 9. Table: `Sales.ShoppingCarts`
*   `CartID` (INT, Primary Key, IDENTITY): Temporary cart reference.
*   `CustomerID` (INT, FK -> `Security.Users.UserID`, ON DELETE CASCADE): Associated user.
*   `ProductID` (INT, FK -> `Catalog.Products.ProductID`, ON DELETE CASCADE): Target product.
*   `Quantity` (INT, NOT NULL, DEFAULT 1): Selected quantity.
*   `AddedAt` (DATETIME, NOT NULL, DEFAULT GETDATE()).
*   *Constraint*: `CHECK (Quantity > 0)`
*   *Constraint*: Unique constraint on (`CustomerID`, `ProductID`) to prevent duplicate rows for the same cart product.

##### 10. Table: `Sales.Payments`
*   `PaymentID` (INT, Primary Key, IDENTITY): Unique payment record.
*   `OrderID` (INT, FK -> `Sales.Orders.OrderID`, NOT NULL): Referenced order.
*   `PaymentMethod` (VARCHAR(50), NOT NULL): 'CreditCard', 'PayPal', 'BankTransfer', 'Crypto'.
*   `TransactionReference` (VARCHAR(100), UNIQUE, NOT NULL): Gateway transaction token.
*   `AmountPaid` (DECIMAL(12,2), NOT NULL): Paid amount.
*   `PaymentStatus` (VARCHAR(20), NOT NULL): 'Success', 'Failed', 'Pending'.
*   `PaymentDate` (DATETIME, NOT NULL, DEFAULT GETDATE()).
*   *Constraint*: `CHECK (AmountPaid > 0)`

#### Schema: `Audit`
Tracks administrative and system actions.

##### 11. Table: `Audit.InventoryHistory`
*   `AuditID` (INT, Primary Key, IDENTITY): System log index.
*   `ProductID` (INT, NOT NULL): Target item ID.
*   `OldStockLevel` (INT, NOT NULL): Quantity before edit.
*   `NewStockLevel` (INT, NOT NULL): Quantity after edit.
*   `ChangeReason` (VARCHAR(150), NOT NULL): Reason (e.g., 'Order Fulfilled', 'Manual Adjustment', 'Restock').
*   `ModifiedBy` (VARCHAR(50), NOT NULL, DEFAULT SUSER_SNAME()): User/system session name.
*   `ChangedAt` (DATETIME, NOT NULL, DEFAULT GETDATE()).

##### 12. Table: `Audit.SystemLogs`
*   `LogID` (BIGINT, Primary Key, IDENTITY): Chronological ID.
*   `LogSeverity` (VARCHAR(10), NOT NULL): 'INFO', 'WARN', 'ERROR', 'FATAL'.
*   `SourceModule` (VARCHAR(50), NOT NULL): Node.js/Stored Procedure identifier.
*   `LogMessage` (VARCHAR(MAX), NOT NULL): Full detail of action/exception.
*   `ContextData` (VARCHAR(MAX), NULL): Structured string representing runtime arguments.
*   `LoggedAt` (DATETIME, NOT NULL, DEFAULT GETDATE()).

---

## 4. Entity Relationships

```
[Security.Users] 1 <----> N [Security.UserRoles] N <----> 1 [Security.Roles]
     |
     | 1
     +----> N [Sales.Orders] 1 <----> N [Sales.OrderDetails] N <----> 1 [Catalog.Products]
     |                                                                         ^
     | 1                                                                       | 1
     +----> N [Sales.ShoppingCarts] N <----------------------------------------+
     |                                                                         | 1
     |                                                                         +----> 1 [Catalog.Inventory]
[Sales.Orders] 1 <----> 1 [Sales.Payments]
[Catalog.Categories] 1 (Parent) <----> N [Catalog.Categories] (Child)
[Catalog.Categories] 1 <----> N [Catalog.Products]
```

### Relationship Rules & Referential Integrity (RI)
1.  **Users & Roles (M:N)**: Normalized using `Security.UserRoles` join table. Enforces Cascade Delete: if a User or Role is deleted, the corresponding mapping record is dropped.
2.  **Users & Orders (1:N)**: A customer can place many orders. If a user is deleted, parent orders must be protected (No-Action/Restrict rule via foreign key constraints, or logical soft-deletes).
3.  **Orders & OrderDetails (1:N)**: Represents the breakdown of items. Cascade Delete is active on the foreign key linking `OrderDetails` to `Orders` to ensure line items drop automatically if an entire order transaction is rolled back or dropped.
4.  **Categories & Products (1:N)**: A product belongs to exactly one category. Restricts category deletion if associated products exist (`ON DELETE NO ACTION`).
5.  **Product & Inventory (1:1)**: Logical mapping. Handled via a unique foreign key linking `Catalog.Inventory.ProductID` directly to `Catalog.Products.ProductID`.
6.  **Orders & Payments (1:1)**: Managed by mapping the foreign key `Sales.Payments.OrderID` to `Sales.Orders.OrderID` with a UNIQUE constraint, ensuring an order is processed via a single successful payment transaction.

---

## 5. Implementation of Advanced Database Features (SQL Server 2014)

This section defines the implementation logic for the 20 database concepts requested, adapted for the SQL Server 2014 engine.

### DB-01 to DB-03: SQL Queries, Joins, & Subqueries
*   **Complex Joining**: OLAP extraction and backend order summary screens rely on multi-way joins linking `Users`, `Orders`, `OrderDetails`, `Products`, and `Payments` using `INNER JOIN`, `LEFT OUTER JOIN` (for products without active orders), and `CROSS JOIN` (for matrix reporting of active categories vs active customer locations).
*   **Subqueries & CTEs**: Recursive CTEs (Common Table Expressions) are used to traverse category hierarchies (`ParentCategoryID`). Correlated subqueries using the `EXISTS` operator evaluate customer activity statuses:
    ```sql
    -- Example Logical Pattern: Identifying customers who purchased electronics but no active cart items
    SELECT u.Username, u.Email FROM Security.Users u
    WHERE EXISTS (
        SELECT 1 FROM Sales.Orders o
        INNER JOIN Sales.OrderDetails od ON o.OrderID = od.OrderID
        INNER JOIN Catalog.Products p ON od.ProductID = p.ProductID
        INNER JOIN Catalog.Categories c ON p.CategoryID = c.CategoryID
        WHERE o.CustomerID = u.UserID AND c.CategoryName = 'Electronics'
    )
    AND NOT EXISTS (
        SELECT 1 FROM Sales.ShoppingCarts sc WHERE sc.CustomerID = u.UserID
    );
    ```

### DB-04: Views
*   **Standard View**: `Catalog.vw_ActiveProductCatalog` acts as a security boundary by exposing active listings and current inventories without exposing discount structures or warehouse shelf locations.
*   **Indexed View (Materialized)**: `Sales.vw_CategorySalesSummary` calculates total aggregated sales and line-item counts per category. In SQL Server 2014, creating an index on this view materializes it into disk storage, optimizing dashboard load times:
    *   *Requirements*: Schema binding (`WITH SCHEMABINDING`) and grouping via `COUNT_BIG(*)`.

### DB-05: Constraints
*   **Primary/Foreign Keys**: Strict primary keys on all tables. Foreign keys configured with explicit referential integrity rules (`ON DELETE CASCADE` or `ON DELETE NO ACTION`).
*   **Check Constraints**: Enforces business logic directly at the engine level:
    *   Price checks: `Price > 0`.
    *   Email structures: `Email LIKE '%_@__%.__%'`.
    *   Inventory controls: `StockLevel >= 0`.

### DB-06: Stored Procedures
All critical e-commerce writes must execute via transaction-wrapped stored procedures, securing the API layer from direct data manipulations.
*   **`Sales.sp_CreateOrder`**: Handles checkout processes. It accepts parameters (CustomerID, CartItems array XML, ShippingAddress), starts a transaction, performs validation checks, inserts headers, records order details, updates inventories, handles stock exceptions, and returns the generated `OrderID`. Includes error logging via `TRY...CATCH`.

### DB-07: Functions (UDFs)
*   **Scalar Function (`Catalog.fn_CalculateSalesTax`)**: Accepts state codes and item costs to calculate and return regional sales tax.
*   **Inline Table-Valued Function (`Sales.fn_GetCustomerOrderHistory`)**: Accepts a `CustomerID` parameter and returns a structured record set of previous order summaries.

### DB-08: Triggers
*   **`Catalog.tr_UpdateInventory_AfterOrder` (AFTER INSERT)**: Triggers on `Sales.OrderDetails` inserts. Decrements item quantities in `Catalog.Inventory` and creates records in `Audit.InventoryHistory`.
*   **`Catalog.tr_ProductDelete_InsteadOf` (INSTEAD OF DELETE)**: Runs on `Catalog.Products`. Instead of purging records, it soft-deletes them by setting `IsDiscontinued = 1` and flag-cleans active shopping carts, preventing broken foreign keys.

### DB-09: Transaction Management
*   **Isolation Levels**:
    *   *Read Committed*: The default level used for standard catalog reads.
    *   *Serializable*: Explicitly requested inside order placements using `SET TRANSACTION ISOLATION LEVEL SERIALIZABLE` to prevent phantom reads and double-allocation anomalies.
*   **Transactional Block Template**:
    ```sql
    -- Logical block design
    BEGIN TRY
        BEGIN TRANSACTION;
        -- 1. Check stock with rowlock (HOLDLOCK/UPDLOCK)
        -- 2. Deduct inventory
        -- 3. Write sales logs
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        -- Log exception to Audit.SystemLogs
    END CATCH;
    ```

### DB-10 & DB-11: Indexing & Query Optimization
*   **Index Structure**:
    *   *Clustered Indexes*: Created by default on integer Primary Keys.
    *   *Non-Clustered Indexes*: Built on all Foreign Keys (e.g., `ProductID` in `Inventory`, `CustomerID` in `Orders`) to speed up join processes.
    *   *Covering Index*: Multi-column index created on `Sales.Orders(CustomerID, OrderDate) INCLUDE (TotalAmount, OrderStatus)` to serve historical dashboard lookups without reading base tables.
*   **Query Optimization**: Using SQL Server 2014 Execution Plans to locate table scans and recommend index modifications. Includes setting index fill factors (e.g., 80% on highly volatile tables like `OrderDetails`) to reduce page splits.

### DB-12: Database Recovery Strategy
*   **Recovery Model**: Configure the database with the **Full Recovery Model** to support point-in-time recovery.
*   **Backup Cadence**:
    *   *Weekly Full Backup* (typically Sundays at 01:00).
    *   *Daily Differential Backups* (Monday - Saturday at 02:00).
    *   *Hourly Transaction Log Backups* (Every hour during production operations).

### DB-13: OLTP Processing
*   Normalizes standard structures to 3NF/BCNF. Uses localized transaction locks (`ROWLOCK`) to support multi-user operations.

### DB-19: JSON Data Storage (SQL Server 2014 Adaptation)
*SQL Server 2014 lacks native JSON functions.*
*   **Storage**: Stored as `VARCHAR(MAX)` or `NVARCHAR(MAX)` in the `JSONAttributes` field of the `Catalog.Products` table.
*   **Validation**: Enforced using a table CHECK constraint calling a custom parsing scalar function (`Catalog.fn_IsValidJSON`). The function parses string structures using token verification rules, matching basic brace structures `{}` or `[]`.
*   **Retrieval**: To query JSON attributes directly in SQL, we write scalar functions utilizing `SUBSTRING` and `CHARINDEX` to parse key-value patterns, or delegate JSON schema parsing to the Node.js application tier before rendering.

### DB-20: Role-Based Security
Enforces role separation at the database engine level:
*   **SQL Server Logins**: Creates application-level logins for the Web App and DBA roles.
*   **Schema Division**: Separates database access by schema (`Security`, `Catalog`, `Sales`, `Audit`).
*   **Database Roles**:
    *   `db_web_app`: Only has execution rights (`GRANT EXECUTE`) on specific Stored Procedures in the `Sales` and `Catalog` schemas, and read rights on `Catalog.vw_ActiveProductCatalog`. It cannot write to tables directly.
    *   `db_etl_worker`: Permissions restricted to bulk reading OLTP audit logs and executing write procedures inside the `DWH` schema.

---

## 6. Node.js & Express.js API Design

The application server manages JWT validation, exposes routing modules, and interfaces with SQL Server 2014 using connection pools.

### Route Configurations & Endpoints

#### IAM Module: `/api/auth`
*   `POST /api/auth/register`: Creates web users. Triggers `Security.Users` setup.
*   `POST /api/auth/login`: Validates password hashes and issues JWT tokens.

#### Catalog Module: `/api/products`
*   `GET /api/products`: Queries view `Catalog.vw_ActiveProductCatalog`. Supports category search filters.
*   `GET /api/products/:id`: Returns product details.
*   `POST /api/products`: *(Admin Only)* Saves products. Formats variable specifications into JSON strings before inserting them into `JSONAttributes`.
*   `PUT /api/products/:id`: *(Admin Only)* Updates catalog attributes.
*   `DELETE /api/products/:id`: *(Admin Only)* Triggers `Catalog.tr_ProductDelete_InsteadOf` for soft deletion.

#### Checkout Module: `/api/cart`
*   `GET /api/cart`: Returns active items for a logged-in user.
*   `POST /api/cart`: Adds items or updates quantity in `Sales.ShoppingCarts`.
*   `DELETE /api/cart/:productId`: Removes products from a user's cart.

#### Transactions Module: `/api/orders`
*   `POST /api/orders/checkout`: Initiates checkout. Passes data to `Sales.sp_CreateOrder` inside a serialized database transaction pool.
*   `GET /api/orders/history`: Calls `Sales.fn_GetCustomerOrderHistory` to return a user's order history.
*   `GET /api/orders/details/:id`: Returns order metadata and items.

#### Analytics Module: `/api/analytics`
*   `GET /api/analytics/dashboard`: *(Admin/Manager Only)* Runs multi-dimensional analytical queries on the warehouse schemas.

---

## 7. Frontend Pages Design (React + Vite + Bootstrap)

The frontend is structured as a Single Page Application (SPA) using React Router and styled with Bootstrap for a clean dashboard interface.

### Page Components Architecture

```
[App Root]
  |
  +---> [Public Layout]
  |       +---> /login (LoginPage)
  |       +---> /register (RegisterPage)
  |       +---> / (ProductCatalogPage)
  |       +---> /product/:id (ProductDetailsPage)
  |
  +---> [Customer Layout (Protected)]
  |       +---> /cart (ShoppingCartPage)
  |       +---> /checkout (CheckoutPage)
  |       +---> /orders (OrderHistoryPage)
  |
  +---> [Admin/Manager Layout (Protected)]
          +---> /admin/products (ManageProductsPage)
          +---> /admin/dashboard (AnalyticalDashboardPage)
```

### Core UI Views

1.  **Product Catalog Screen**:
    *   *Features*: Responsive product grid. Includes sidebar category navigation, search fields, and quick-add actions.
    *   *Dynamic UI*: Utilizes custom badges for sale items (comparing `Price` against `DiscountPrice`).
2.  **Product Details Screen**:
    *   *Features*: High-res image display, pricing indicators, and stock availability flags.
    *   *JSON Rendering*: Dynamically unpacks and renders metadata attributes stored in `JSONAttributes` as a specification table.
3.  **Shopping Cart & Checkout Screen**:
    *   *Features*: Editable quantities, real-time total calculations, and secure checkout forms.
4.  **Executive Analytical Dashboard**:
    *   *Features*: Interactive sales charts, inventory warning meters, and aggregate metrics.
    *   *OLAP Visualizations*: Renders multi-dimensional metrics (e.g., quarterly sales by product category or geographic cohort) using Chart.js, sourced from the OLAP module APIs.

---

## 8. Data Warehouse (OLAP) & Analytics Architecture

SmartMart implements a dedicated Data Warehouse to support long-term trend analysis and business intelligence reporting.

### Star Schema vs Snowflake Schema Architecture

The warehouse supports two operational schemas in `smartmart_dwh` to demonstrate multiple design approaches:

```
                  STAR SCHEMA                           SNOWFLAKE SCHEMA
          
          +-----------------------+               +-----------------------+
          |      Dim_Customer     |               |      Dim_Customer     |
          +-----------------------+               +-----------------------+
          | CustomerKey (PK)      |               | CustomerKey (PK)      |
          | CustomerID            |               | CustomerID            |
          | CustomerName          |               | CustomerName          |
          | Email                 |               | CityKey (FK) ---------+---> +------------------+
          | City                  |               | Email                 |     |     Dim_City     |
          | Country               |               +-----------------------+     +------------------+
          +-----------------------+                           |                 | CityKey (PK)     |
                      |                                       v                 | CityName         |
                      | 1                                 1  / \                | State            |
                      |                                     /   \               | CountryKey (FK) -+--> +------------------+
                      v N                                  /     \ N            +------------------+    |   Dim_Country    |
          +-----------------------+                       /       \                                     +------------------+
          |    Fact_SalesOrder    |                      /         \                                    | CountryKey (PK)  |
          +-----------------------+                     /           \                                   | CountryName      |
          | SalesOrderKey (PK)    |                    /             \                                  +------------------+
          | DateKey (FK)          |<------------------+               \
          | CustomerKey (FK)      |                                    \
          | ProductKey (FK)       |<-------------+                      \
          | Quantity              |              |                       \
          | LineTotal             |              | 1                      \
          | TaxAmount             |              |                         \
          | NetAmount             |              |                          \
          +-----------------------+              |                           \
                      ^                          |                            \
                      | N                        |                             \
                      | 1                        |                              \
          +-----------------------+    +-------------------+                     \
          |        Dim_Date       |    |    Dim_Product    |                      \
          +-----------------------+    +-------------------+                       \
          | DateKey (PK)          |    | ProductKey (PK)   |                        \
          | FullDate              |    | ProductID         |                         \
          | DayOfWeek             |    | ProductName       |                          \
          | Month                 |    | SKU               |                           \
          | Quarter               |    | CategoryKey (FK) -+---> +--------------------+   \
          | Year                  |    +-------------------+     |    Dim_Category    |    \
          +-----------------------+                              +--------------------+     \
                                                                 | CategoryKey (PK)   |      \
                                                                 | CategoryName       |       \
                                                                 | ParentCategoryKey -+--------+ (Self-Reference)
                                                                 +--------------------+
```

#### Star Schema Components
*   **`Fact_SalesOrder`**: Central table containing numeric measures (`Quantity`, `LineTotal`, `TaxAmount`, `NetAmount`).
*   **`Dim_Customer`**: Flat customer details (attributes: City, Country, Activity Status).
*   **`Dim_Product`**: Flat catalog details (attributes: Name, SKU, Category, Brand, Cost).
*   **`Dim_Date`**: Time dimension tracking calendar attributes (Day of Week, Month, Quarter, Year).

#### Snowflake Schema Components
*   Attributes in `Dim_Customer` and `Dim_Product` are normalized to remove redundancy:
    *   `Dim_Customer` references `Dim_City`, which in turn references `Dim_Country`.
    *   `Dim_Product` references `Dim_Category` (maintaining hierarchical structure via self-joins).

---

## 9. Data Cubes & OLAP Query Implementations

OLAP queries analyze sales trends across multiple dimensions by utilizing analytical functions and aggregation extensions in SQL Server 2014.

### 1. Multi-Dimensional Data Cube (Using CUBE & ROLLUP)
This query computes aggregate sales across different hierarchies (Year, Month, Category) using `CUBE` and `ROLLUP` to generate summary rows for analytical dashboards.

```sql
-- Logical template generating aggregated sales cubes
SELECT 
    d.Year AS OrderYear,
    d.Month AS OrderMonth,
    p.CategoryName,
    SUM(f.LineTotal) AS TotalSales,
    COUNT(f.SalesOrderKey) AS TransactionCount,
    GROUPING(d.Year) AS IsYearAggregated,
    GROUPING(p.CategoryName) AS IsCategoryAggregated
FROM Fact_SalesOrder f
INNER JOIN Dim_Date d ON f.DateKey = d.DateKey
INNER JOIN Dim_Product p ON f.ProductKey = p.ProductKey
GROUPING SETS (
    (d.Year, d.Month, p.CategoryName), -- Detailed row
    (d.Year, p.CategoryName),          -- Category sales per year
    (d.Year),                          -- Overall sales per year
    ()                                 -- Grand total
);
```

### 2. Window Functions for Trend Analysis
To evaluate business performance, these queries compute rolling balances, running counts, and year-over-year growth matrices directly from the warehouse:

```sql
-- Compute 3-Month Running Average of Sales by Product Category
SELECT 
    d.Year,
    d.Month,
    p.CategoryName,
    SUM(f.LineTotal) AS MonthlySales,
    AVG(SUM(f.LineTotal)) OVER (
        PARTITION BY p.CategoryName 
        ORDER BY d.Year, d.Month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS ThreeMonthMovingAvg
FROM Fact_SalesOrder f
INNER JOIN Dim_Date d ON f.DateKey = d.DateKey
INNER JOIN Dim_Product p ON f.ProductKey = p.ProductKey
GROUP BY d.Year, d.Month, p.CategoryName;
```

---

## 10. Database Security Model (Roles, Schemas & Policies)

SmartMart enforces strict access control rules using security schemas, custom database roles, and view filters.

```
                  SECURITY BOUNDARIES & SCHEMAS
                  
       API SERVER LOGINS                   DBA MANAGER LOGINS
               |                                    |
               v                                    v
     [db_web_app Database Role]            [db_owner Role]
               |                                    |
               | (GRANT EXECUTE Only)               | (FULL CONTROL)
               v                                    v
     +------------------------------------------------------+
     |                DATABASE INSTANCE: smartmart          |
     |                                                      |
     |  +-------------------+        +-------------------+  |
     |  |  Schema: Catalog  |        |   Schema: Sales   |  |
     |  |  ---------------- |        |   -------------   |  |
     |  |  - Products       |        |   - Orders        |  |
     |  |  - Inventory      |        |   - OrderDetails  |  |
     |  |  - vw_ActiveCat   |        |   - sp_CreateOrder|  |
     |  +-------------------+        +-------------------+  |
     |            ^                            ^            |
     |            | (Restricted Access via View|            |
     |            +----------------------------+            |
     |                         |                            |
     |               [Security.Users]                       |
     +------------------------------------------------------+
```

### Access Control Configurations

1.  **Schema Encapsulation**:
    *   Direct data modifications (INSERT, UPDATE, DELETE) are blocked for non-admin database users on tables in the `Sales` and `Catalog` schemas. All changes must execute through designated stored procedures.
2.  **Database Level Access Matrix**:

| Security Role | Allowed Schemas / Objects | Allowed Access Type | Purpose |
| :--- | :--- | :--- | :--- |
| **`db_web_app`** | `Catalog.vw_ActiveProductCatalog`, `Sales.sp_CreateOrder`, `Sales.fn_GetCustomerOrderHistory` | SELECT, EXECUTE | Standard Node.js client service credentials. |
| **`db_etl_worker`**| `Audit.*`, `smartmart_dwh.*` | SELECT (OLTP Audits), INSERT/UPDATE (DWH) | ETL extraction and loading service credentials. |
| **`db_manager`** | `smartmart_dwh.Fact_SalesOrder`, `smartmart_dwh.Dim_*` | SELECT | Analytical access for executive dashboard tasks. |

3.  **Application-Level Security Layer**:
    *   Sensitive parameters (Passwords, Session Keys) are encrypted using standard Node.js utility hashes (`bcrypt`) before being queried.
    *   SQL injection risks are mitigated by wrapping queries in parameterized statements using SQL Server inputs via the Express backend driver.
