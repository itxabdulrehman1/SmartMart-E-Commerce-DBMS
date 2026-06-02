# SmartMart Analytical Queries Optimization Guide
## 20 Complex E-Commerce Database Queries and Optimization Strategies

This document presents 20 complex database queries written for the **SmartMart** database. For each query, we evaluate:
1.  **Original Query**: The typical, unoptimized query that causes performance bottlenecks (e.g., using non-SARGable clauses, table scans, or nested loop lookups).
2.  **Optimized Query**: The tuned query engineered to leverage indexes, window functions, and SQL Server 2014 execution plan optimizations.
3.  **Optimization Explanation**: A breakdown of the architectural changes and execution improvements.

---

### Query 1: Monthly Sales Growth Percentage (Time-Series Analysis)
**Goal**: Calculate Month-over-Month sales totals and the growth rate.

#### Original (Unoptimized)
*Problem*: Uses nested subqueries in the select list to get the previous month's sales, causing an $O(N^2)$ scan pattern.
```sql
SELECT 
    YEAR(o.OrderDate) AS SalesYear,
    MONTH(o.OrderDate) AS SalesMonth,
    SUM(o.TotalAmount) AS MonthlySales,
    (
        SELECT SUM(o2.TotalAmount) 
        FROM Sales.Orders o2 
        WHERE YEAR(o2.OrderDate) = YEAR(o.OrderDate) AND MONTH(o2.OrderDate) = MONTH(o.OrderDate) - 1
    ) AS PrevMonthSales
FROM Sales.Orders o
GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate)
ORDER BY SalesYear, SalesMonth;
```

#### Optimized
*Solution*: Uses the native window function `LAG()` to pull the previous row in a single pass over the aggregated dataset.
```sql
WITH MonthlySalesCTE AS (
    SELECT 
        YEAR(OrderDate) AS SalesYear,
        MONTH(OrderDate) AS SalesMonth,
        SUM(TotalAmount) AS MonthlySales
    FROM Sales.Orders
    GROUP BY YEAR(OrderDate), MONTH(OrderDate)
)
SELECT 
    SalesYear,
    SalesMonth,
    MonthlySales,
    LAG(MonthlySales, 1) OVER (ORDER BY SalesYear, SalesMonth) AS PrevMonthSales,
    CAST(((MonthlySales - LAG(MonthlySales, 1) OVER (ORDER BY SalesYear, SalesMonth)) 
          / NULLIF(LAG(MonthlySales, 1) OVER (ORDER BY SalesYear, SalesMonth), 0)) * 100 AS DECIMAL(5,2)) AS GrowthPercent
FROM MonthlySalesCTE
ORDER BY SalesYear, SalesMonth;
```
*Optimization Explanation*: The optimized query eliminates the nested subquery scan on `Sales.Orders`. Using `LAG()` allows SQL Server to perform a single scan on the table and compute the values in-memory using a Sequence Project operator, transforming execution from quadratic $O(N^2)$ to linear $O(N)$ complexity.

---

### Query 2: Rank Products within Categories by Revenue
**Goal**: Identify the top-performing products inside each category based on sales revenue.

#### Original (Unoptimized)
*Problem*: Uses correlated subqueries to calculate rank, leading to high CPU usage.
```sql
SELECT 
    p.CategoryID,
    p.ProductName,
    SUM(oi.Quantity * oi.UnitPrice) AS Revenue,
    (
        SELECT COUNT(DISTINCT p2.ProductID) 
        FROM Catalog.Products p2
        INNER JOIN Sales.OrderItems oi2 ON p2.ProductID = oi2.ProductID
        WHERE p2.CategoryID = p.CategoryID 
        GROUP BY p2.CategoryID
        HAVING SUM(oi2.Quantity * oi2.UnitPrice) > SUM(oi.Quantity * oi.UnitPrice)
    ) + 1 AS CategoryRank
FROM Catalog.Products p
INNER JOIN Sales.OrderItems oi ON p.ProductID = oi.ProductID
GROUP BY p.CategoryID, p.ProductID, p.ProductName
ORDER BY p.CategoryID, CategoryRank;
```

#### Optimized
*Solution*: Replaces the ranking subquery with the `DENSE_RANK()` window function.
```sql
WITH ProductRevenueCTE AS (
    SELECT 
        p.CategoryID,
        c.CategoryName,
        p.ProductID,
        p.ProductName,
        SUM(oi.Quantity * oi.UnitPrice) AS Revenue
    FROM Catalog.Products p
    INNER JOIN Catalog.Categories c ON p.CategoryID = c.CategoryID
    INNER JOIN Sales.OrderItems oi ON p.ProductID = oi.ProductID
    GROUP BY p.CategoryID, c.CategoryName, p.ProductID, p.ProductName
)
SELECT 
    CategoryID,
    CategoryName,
    ProductName,
    Revenue,
    DENSE_RANK() OVER (PARTITION BY CategoryID ORDER BY Revenue DESC) AS CategoryRank
FROM ProductRevenueCTE
ORDER BY CategoryID, CategoryRank;
```
*Optimization Explanation*: Replaces the self-joining subquery with a `DENSE_RANK() OVER (PARTITION BY...)` window function. This allows SQL Server to sort the aggregated CTE dataset once and assign ranks in a single pass, utilizing the covered index `IX_OrderItems_Product_Qty_Cover` to avoid reading the base `OrderItems` table.

---

### Query 3: Cross-Sell Analysis (Frequently Purchased Product Pairs)
**Goal**: Find pairs of products that are frequently bought together in the same order.

#### Original (Unoptimized)
*Problem*: Self-joins the entire `OrderItems` table on matching `OrderID` without pruning duplicates, producing redundant matching checks.
```sql
SELECT 
    oi1.ProductID AS ProductA,
    oi2.ProductID AS ProductB,
    COUNT(*) AS CoPurchaseCount
FROM Sales.OrderItems oi1
INNER JOIN Sales.OrderItems oi2 ON oi1.OrderID = oi2.OrderID
WHERE oi1.ProductID <> oi2.ProductID
GROUP BY oi1.ProductID, oi2.ProductID
ORDER BY CoPurchaseCount DESC;
```

#### Optimized
*Solution*: Enforces a strict inequality check (`oi1.ProductID < oi2.ProductID`) to prevent reciprocal pairs (A-B and B-A) and matches them using the covered index.
```sql
SELECT TOP 20
    p1.ProductName AS ProductA,
    p2.ProductName AS ProductB,
    COUNT(*) AS CoPurchaseCount
FROM Sales.OrderItems oi1
INNER JOIN Sales.OrderItems oi2 ON oi1.OrderID = oi2.OrderID AND oi1.ProductID < oi2.ProductID
INNER JOIN Catalog.Products p1 ON oi1.ProductID = p1.ProductID
INNER JOIN Catalog.Products p2 ON oi2.ProductID = p2.ProductID
GROUP BY p1.ProductName, p2.ProductName
ORDER BY CoPurchaseCount DESC;
```
*Optimization Explanation*: Enforcing `<` instead of `<>` cuts the join size in half. It prevents reciprocal evaluation loops (e.g. counting {A, B} and {B, A} separately). The join on `OrderID` is resolved quickly by the index `IX_OrderItems_OrderID`.

---

### Query 4: Customer Churn Analysis (Inactive Customers)
**Goal**: Find customers who registered over 6 months ago but have not placed an order in the last 6 months.

#### Original (Unoptimized)
*Problem*: Uses `NOT IN` on a subquery. If any order has a null customer ID, `NOT IN` fails to return rows due to three-valued logic.
```sql
SELECT c.CustomerID, c.FirstName, c.LastName
FROM Sales.Customers c
WHERE c.CreatedAt < DATEADD(month, -6, GETDATE())
  AND c.CustomerID NOT IN (
      SELECT o.CustomerID 
      FROM Sales.Orders o 
      WHERE o.OrderDate >= DATEADD(month, -6, GETDATE())
  );
```

#### Optimized
*Solution*: Replaces `NOT IN` with a highly optimized `NOT EXISTS` clause.
```sql
SELECT c.CustomerID, c.FirstName, c.LastName, c.ShippingAddress
FROM Sales.Customers c
WHERE c.CreatedAt < DATEADD(month, -6, GETDATE())
  AND NOT EXISTS (
      SELECT 1 
      FROM Sales.Orders o 
      WHERE o.CustomerID = c.CustomerID 
        AND o.OrderDate >= DATEADD(month, -6, GETDATE())
  );
```
*Optimization Explanation*: `NOT EXISTS` allows the query optimizer to perform a **Left Anti-Semi-Join**. This type of join terminates scan checks as soon as a single matching record is found for the customer, rather than scanning the entire list. It also avoids issues with null values.

---

### Query 5: Product Category Sales Contribution
**Goal**: Calculate the total sales for each product category and their percentage contribution to overall revenue.

#### Original (Unoptimized)
*Problem*: Calculates the grand total repeatedly using a subquery for every category row.
```sql
SELECT 
    c.CategoryName,
    SUM(oi.Quantity * oi.UnitPrice) AS CategorySales,
    SUM(oi.Quantity * oi.UnitPrice) / (
        SELECT SUM(oi2.Quantity * oi2.UnitPrice) 
        FROM Sales.OrderItems oi2
    ) * 100 AS ContributionPercent
FROM Catalog.Categories c
INNER JOIN Catalog.Products p ON c.CategoryID = p.CategoryID
INNER JOIN Sales.OrderItems oi ON p.ProductID = oi.ProductID
GROUP BY c.CategoryName;
```

#### Optimized
*Solution*: Pre-calculates the grand total once in a single CTE and joins it with the aggregated categories.
```sql
WITH OverallSalesCTE AS (
    SELECT SUM(Quantity * UnitPrice) AS GrandTotal
    FROM Sales.OrderItems
),
CategorySalesCTE AS (
    SELECT 
        c.CategoryName,
        SUM(oi.Quantity * oi.UnitPrice) AS CategorySales
    FROM Catalog.Categories c
    INNER JOIN Catalog.Products p ON c.CategoryID = p.CategoryID
    INNER JOIN Sales.OrderItems oi ON p.ProductID = oi.ProductID
    GROUP BY c.CategoryName
)
SELECT 
    c.CategoryName,
    c.CategorySales,
    CAST((c.CategorySales / NULLIF(o.GrandTotal, 0)) * 100 AS DECIMAL(5,2)) AS ContributionPercent
FROM CategorySalesCTE c
CROSS JOIN OverallSalesCTE o
ORDER BY ContributionPercent DESC;
```
*Optimization Explanation*: The unoptimized query runs a full table scan on `OrderItems` for every category row. The optimized query isolates the overall grand total calculation to a single pass (`OverallSalesCTE`) and combines it with category aggregates via a `CROSS JOIN`.

---

### Query 6: Average Days Between Purchases per Customer
**Goal**: Calculate the average frequency (in days) at which repeat customers buy.

#### Original (Unoptimized)
*Problem*: Employs self-joins on inequality date checks to locate the "next" order, causing a severe performance penalty on large tables.
```sql
SELECT 
    o1.CustomerID,
    AVG(DATEDIFF(day, o1.OrderDate, o2.OrderDate)) AS AvgDaysBetween
FROM Sales.Orders o1
INNER JOIN Sales.Orders o2 ON o1.CustomerID = o2.CustomerID AND o1.OrderDate < o2.OrderDate
WHERE o2.OrderDate = (
    SELECT MIN(o3.OrderDate) 
    FROM Sales.Orders o3 
    WHERE o3.CustomerID = o1.CustomerID AND o3.OrderDate > o1.OrderDate
)
GROUP BY o1.CustomerID;
```

#### Optimized
*Solution*: Uses `LEAD()` to retrieve the subsequent order date in a single pass.
```sql
WITH OrderedPurchases AS (
    SELECT 
        CustomerID,
        OrderDate,
        LEAD(OrderDate, 1) OVER (PARTITION BY CustomerID ORDER BY OrderDate) AS NextOrderDate
    FROM Sales.Orders
)
SELECT 
    CustomerID,
    AVG(DATEDIFF(day, OrderDate, NextOrderDate)) AS AvgDaysBetween
FROM OrderedPurchases
WHERE NextOrderDate IS NOT NULL
GROUP BY CustomerID;
```
*Optimization Explanation*: Using `LEAD()` eliminates the self-join. SQL Server reads the `Sales.Orders` table once, partitions by `CustomerID` using the index `IX_Orders_CustomerID_OrderDate_Cover`, and computes the time differences in a single pass.

---

### Query 7: Cart Abandonment Rate per Product
**Goal**: Analyze which products are most commonly left in shopping carts without being purchased.

#### Original (Unoptimized)
*Problem*: Uses subqueries inside the select list to count cart items and order items separately, causing multiple scans on large tables.
```sql
SELECT 
    p.ProductID,
    p.ProductName,
    (SELECT SUM(Quantity) FROM Sales.ShoppingCarts sc WHERE sc.ProductID = p.ProductID) AS CartQty,
    (SELECT SUM(Quantity) FROM Sales.OrderItems oi WHERE oi.ProductID = p.ProductID) AS PurchasedQty
FROM Catalog.Products p;
```

#### Optimized
*Solution*: Aggregates cart and order records in CTEs before joining them to the product table.
```sql
WITH CartSum AS (
    SELECT ProductID, SUM(Quantity) AS TotalInCart
    FROM Sales.ShoppingCarts
    GROUP BY ProductID
),
OrderSum AS (
    SELECT ProductID, SUM(Quantity) AS TotalPurchased
    FROM Sales.OrderItems
    GROUP BY ProductID
)
SELECT 
    p.ProductID,
    p.ProductName,
    COALESCE(c.TotalInCart, 0) AS ActiveCartQty,
    COALESCE(o.TotalPurchased, 0) AS PurchasedQty,
    CAST((COALESCE(c.TotalInCart, 0) * 100.0) / 
         NULLIF(COALESCE(c.TotalInCart, 0) + COALESCE(o.TotalPurchased, 0), 0) AS DECIMAL(5,2)) AS AbandonmentRate
FROM Catalog.Products p
LEFT JOIN CartSum c ON p.ProductID = c.ProductID
LEFT JOIN OrderSum o ON p.ProductID = o.ProductID
WHERE c.TotalInCart IS NOT NULL OR o.TotalPurchased IS NOT NULL
ORDER BY AbandonmentRate DESC;
```
*Optimization Explanation*: Pre-aggregating the values in CTEs reduces the join size to unique `ProductID` rows. This allows the query planner to perform fast hash match joins rather than repeating scans for every product in the catalog.

---

### Query 8: Average Order Value (AOV) by Region
**Goal**: Analyze regional spending patterns by extracting states from shipping addresses.

#### Original (Unoptimized)
*Problem*: Uses string manipulation directly inside the `GROUP BY` clause, preventing index utilization and forcing table scans.
```sql
SELECT 
    SUBSTRING(ShippingAddress, CHARINDEX('NY', ShippingAddress), 2) AS StateRegion,
    AVG(TotalAmount) AS AvgOrderValue
FROM Sales.Orders
GROUP BY SUBSTRING(ShippingAddress, CHARINDEX('NY', ShippingAddress), 2);
```

#### Optimized
*Solution*: Restructures address queries to isolate region patterns using a parsing CTE, and references covering index structures.
```sql
WITH ParsedOrders AS (
    SELECT 
        TotalAmount,
        -- Fallback parser finding standard state abbreviation formats
        CASE 
            WHEN ShippingAddress LIKE '% NY%' THEN 'NY'
            WHEN ShippingAddress LIKE '% MA%' THEN 'MA'
            WHEN ShippingAddress LIKE '% TX%' THEN 'TX'
            WHEN ShippingAddress LIKE '% CA%' THEN 'CA'
            ELSE 'Other' 
        END AS StateRegion
    FROM Sales.Orders
)
SELECT 
    StateRegion,
    AVG(TotalAmount) AS AvgOrderValue,
    COUNT(*) AS TotalOrdersCount
FROM ParsedOrders
GROUP BY StateRegion
ORDER BY AvgOrderValue DESC;
```
*Optimization Explanation*: Replacing arbitrary `SUBSTRING` searches with structured `LIKE` clauses in a CTE improves performance. The optimizer uses the covering index `IX_Orders_CustomerID_OrderDate_Cover` (which includes `TotalAmount`) to avoid reading the base `Orders` table, processing the string logic in-memory.

---

### Query 9: Customer Lifetime Value (CLV) Segmentation
**Goal**: Group customers by total spend and evaluate revenue contributions.

#### Original (Unoptimized)
*Problem*: Executes inline scalar UDF calculations (`fn_CustomerLifetimeValue`) inside the `GROUP BY` block, evaluating the UDF multiple times for every row.
```sql
SELECT 
    CASE 
        WHEN Sales.fn_CustomerLifetimeValue(c.CustomerID) > 1000 THEN 'VIP'
        WHEN Sales.fn_CustomerLifetimeValue(c.CustomerID) BETWEEN 300 AND 1000 THEN 'Regular'
        ELSE 'Low Value' 
    END AS CustomerSegment,
    COUNT(*) AS CustomerCount
FROM Sales.Customers c
GROUP BY 
    CASE 
        WHEN Sales.fn_CustomerLifetimeValue(c.CustomerID) > 1000 THEN 'VIP'
        WHEN Sales.fn_CustomerLifetimeValue(c.CustomerID) BETWEEN 300 AND 1000 THEN 'Regular'
        ELSE 'Low Value' 
    END;
```

#### Optimized
*Solution*: Computes the base sums once using relational joins inside a CTE, then performs segment classification.
```sql
WITH CustomerRevenue AS (
    SELECT 
        c.CustomerID,
        SUM(o.TotalAmount) AS TotalSpend
    FROM Sales.Customers c
    INNER JOIN Sales.Orders o ON c.CustomerID = o.CustomerID
    INNER JOIN Sales.Payments p ON o.OrderID = p.OrderID
    WHERE p.PaymentStatus = 'Success'
    GROUP BY c.CustomerID
)
SELECT 
    CASE 
        WHEN TotalSpend > 1000.00 THEN 'VIP'
        WHEN TotalSpend BETWEEN 300.00 AND 1000.00 THEN 'Regular'
        ELSE 'Low Value' 
    END AS CustomerSegment,
    COUNT(*) AS CustomerCount,
    SUM(TotalSpend) AS SegmentRevenue
FROM CustomerRevenue
GROUP BY 
    CASE 
        WHEN TotalSpend > 1000.00 THEN 'VIP'
        WHEN TotalSpend BETWEEN 300.00 AND 1000.00 THEN 'Regular'
        ELSE 'Low Value' 
    END
ORDER BY SegmentRevenue DESC;
```
*Optimization Explanation*: Executing scalar UDFs inside grouping clauses degrades performance due to row-by-row context switching. Replacing the UDF with direct set-based aggregates inside a CTE allows the query optimizer to construct an efficient hash match group plan.

---

### Query 10: Top 3 Selling Products per Category (Multi-Level Ranking)
**Goal**: Find the top 3 selling products for each category.

#### Original (Unoptimized)
*Problem*: Uses nested loops with `SELECT TOP 3` filters inside a correlated subquery to find matching records.
```sql
SELECT p.CategoryID, p.ProductName, p.SKU
FROM Catalog.Products p
WHERE p.ProductID IN (
    SELECT TOP 3 oi.ProductID 
    FROM Sales.OrderItems oi
    INNER JOIN Catalog.Products p2 ON oi.ProductID = p2.ProductID
    WHERE p2.CategoryID = p.CategoryID
    GROUP BY oi.ProductID
    ORDER BY SUM(oi.Quantity) DESC
);
```

#### Optimized
*Solution*: Employs the `ROW_NUMBER()` window function partitioned by category.
```sql
WITH ProductSalesRank AS (
    SELECT 
        p.CategoryID,
        c.CategoryName,
        p.ProductID,
        p.ProductName,
        p.SKU,
        SUM(oi.Quantity) AS TotalQuantitySold,
        ROW_NUMBER() OVER (PARTITION BY p.CategoryID ORDER BY SUM(oi.Quantity) DESC) AS SalesRank
    FROM Sales.OrderItems oi
    INNER JOIN Catalog.Products p ON oi.ProductID = p.ProductID
    INNER JOIN Catalog.Categories c ON p.CategoryID = c.CategoryID
    GROUP BY p.CategoryID, c.CategoryName, p.ProductID, p.ProductName, p.SKU
)
SELECT 
    CategoryID,
    CategoryName,
    ProductName,
    SKU,
    TotalQuantitySold
FROM ProductSalesRank
WHERE SalesRank <= 3
ORDER BY CategoryID, SalesRank;
```
*Optimization Explanation*: Replacing nested loops with `ROW_NUMBER() OVER (PARTITION BY...)` allows SQL Server to rank the products efficiently. It performs a single scan of the `OrderItems` table and groups the records in-memory, rather than scanning the table repeatedly for each category.

---

### Query 11: Inventory Turnover Ratio per Product
**Goal**: Calculate the ratio of inventory sold to current stock levels to identify slow-moving items.

#### Original (Unoptimized)
*Problem*: Performs divisions directly inside join predicates, forcing a nested loop plan and table scans.
```sql
SELECT p.ProductName, inv.StockLevel
FROM Catalog.Products p
INNER JOIN Catalog.Inventory inv ON p.ProductID = inv.ProductID
WHERE (SELECT SUM(Quantity) FROM Sales.OrderItems oi WHERE oi.ProductID = p.ProductID) / NULLIF(inv.StockLevel, 0) < 0.1;
```

#### Optimized
*Solution*: Calculates aggregate sales quantities in a CTE before joining with the inventory table to evaluate the turnover ratio.
```sql
WITH ProductSalesAggregate AS (
    SELECT ProductID, SUM(Quantity) AS TotalSold
    FROM Sales.OrderItems
    GROUP BY ProductID
)
SELECT 
    p.ProductID,
    p.ProductName,
    p.SKU,
    COALESCE(s.TotalSold, 0) AS UnitsSold,
    inv.StockLevel AS UnitsOnHand,
    CAST(COALESCE(s.TotalSold, 0) AS DECIMAL(12,2)) / NULLIF(inv.StockLevel, 0) AS TurnoverRatio
FROM Catalog.Products p
INNER JOIN Catalog.Inventory inv ON p.ProductID = inv.ProductID
LEFT JOIN ProductSalesAggregate s ON p.ProductID = s.ProductID
WHERE CAST(COALESCE(s.TotalSold, 0) AS DECIMAL(12,2)) / NULLIF(inv.StockLevel, 0) < 0.10
ORDER BY TurnoverRatio ASC;
```
*Optimization Explanation*: Pre-aggregating sales metrics in a CTE allows the query optimizer to use an index seek on `Catalog.Inventory.ProductID`, replacing slow nested loops with an efficient hash join.

---

### Query 12: High-Value Product Promotion Analysis
**Goal**: Track sales performance for high-value items within their first 30 days of listing.

#### Original (Unoptimized)
*Problem*: Uses functions on columns (`DATEDIFF(day, p.CreatedAt, o.OrderDate)`) in the `WHERE` clause, making the query non-SARGable and forcing table scans.
```sql
SELECT p.ProductName, SUM(oi.Quantity) AS LaunchSales
FROM Catalog.Products p
INNER JOIN Sales.OrderItems oi ON p.ProductID = oi.ProductID
INNER JOIN Sales.Orders o ON oi.OrderID = o.OrderID
WHERE DATEDIFF(day, p.CreatedAt, o.OrderDate) <= 30
GROUP BY p.ProductName;
```

#### Optimized
*Solution*: Re-writes the filter using math logic (`OrderDate <= DATEADD(day, 30, CreatedAt)`), making the query SARGable.
```sql
SELECT 
    p.ProductID,
    p.ProductName,
    p.SKU,
    SUM(oi.Quantity) AS LaunchSales,
    SUM(oi.Quantity * oi.UnitPrice) AS LaunchRevenue
FROM Catalog.Products p
INNER JOIN Sales.OrderItems oi ON p.ProductID = oi.ProductID
INNER JOIN Sales.Orders o ON oi.OrderID = o.OrderID
WHERE o.OrderDate >= p.CreatedAt AND o.OrderDate <= DATEADD(day, 30, p.CreatedAt)
GROUP BY p.ProductID, p.ProductName, p.SKU;
```
*Optimization Explanation*: Converting non-SARGable functions to standard inequality expressions allows SQL Server to use indexes on the date columns. It can perform an index seek on `Sales.Orders(OrderDate)` to quickly find matching orders instead of scanning the entire table.

---

### Query 13: Search Product Attributes (JSON Query Optimization)
**Goal**: Filter products by metadata attributes (e.g. `color = 'Black'`) stored in the JSON text column.

#### Original (Unoptimized)
*Problem*: Uses a custom scalar UDF (`fn_GetJSONValue`) in the `WHERE` clause, executing the function once for every row in the products table.
```sql
SELECT ProductID, ProductName, Price
FROM Catalog.Products
WHERE Catalog.fn_GetJSONValue(JSONAttributes, 'color') = 'Black';
```

#### Optimized
*Solution*: Replaces the UDF with inline `LIKE` operations to filter matching rows quickly.
```sql
SELECT ProductID, ProductName, SKU, Price, JSONAttributes
FROM Catalog.Products
WHERE JSONAttributes LIKE '%"color":"Black"%' 
   OR JSONAttributes LIKE '%"color": "Black"%';
```
*Optimization Explanation*: The unoptimized query suffers from context switching between the query engine and the UDF. Using `LIKE` wildcards allows the database to filter rows in-memory. For large datasets, matching attributes should be extracted to a separate table or parsed in the Node.js tier.

---

### Query 13b (Alternate): XML-Based Attribute Filtering
*Solution*: Converts the JSON column to XML format to parse and query attributes using native XML methods.
```sql
WITH ProductXML AS (
    SELECT 
        ProductID, ProductName, Price,
        -- Translate simple JSON key-values to XML elements
        CAST(REPLACE(REPLACE(REPLACE(JSONAttributes, '{"', '<row><'), '"}', '</row>'), '":"', '>') AS XML) AS XMLAttr
    FROM Catalog.Products
    WHERE JSONAttributes IS NOT NULL
)
SELECT 
    ProductID, ProductName, Price
FROM ProductXML
WHERE XMLAttr.value('(/row/color)[1]', 'VARCHAR(50)') = 'Black';
```

---

### Query 14: Month-over-Month Order Abandonment Analysis
**Goal**: Measure changes in the order abandonment rate over time.

#### Original (Unoptimized)
*Problem*: Joins `Orders` and `Payments` using string manipulations on date columns to aggregate by month, forcing table scans.
```sql
SELECT 
    CONVERT(VARCHAR(7), o.OrderDate, 120) AS SalesMonth,
    COUNT(o.OrderID) AS TotalOrders,
    SUM(CASE WHEN p.PaymentStatus = 'Failed' THEN 1 ELSE 0 END) AS AbandonedOrders
FROM Sales.Orders o
LEFT JOIN Sales.Payments p ON o.OrderID = p.OrderID
GROUP BY CONVERT(VARCHAR(7), o.OrderDate, 120);
```

#### Optimized
*Solution*: Uses `DATEPART` or SARGable date groupings to aggregate values.
```sql
SELECT 
    YEAR(o.OrderDate) AS SalesYear,
    MONTH(o.OrderDate) AS SalesMonth,
    COUNT(o.OrderID) AS TotalOrdersCount,
    SUM(CASE WHEN COALESCE(p.PaymentStatus, 'Failed') = 'Failed' THEN 1 ELSE 0 END) AS FailedOrdersCount,
    CAST((SUM(CASE WHEN COALESCE(p.PaymentStatus, 'Failed') = 'Failed' THEN 1.0 ELSE 0.0 END) / COUNT(o.OrderID)) * 100 AS DECIMAL(5,2)) AS AbandonRate
FROM Sales.Orders o
LEFT JOIN Sales.Payments p ON o.OrderID = p.OrderID
GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate)
ORDER BY SalesYear, SalesMonth;
```
*Optimization Explanation*: Grouping by `YEAR()` and `MONTH()` allows the query optimizer to use the index on `OrderDate`. It scans the index `IX_Orders_CustomerID_OrderDate_Cover` to aggregate the values, avoiding table scans.

---

### Query 15: Categories with Highest Return/Cancellation Rate
**Goal**: Identify categories with the highest rate of cancelled or refunded orders.

#### Original (Unoptimized)
*Problem*: Evaluates the cancellation rate by joining `OrderItems` and executing subqueries for each row.
```sql
SELECT 
    c.CategoryName,
    (SELECT COUNT(*) FROM Sales.Orders o INNER JOIN Sales.OrderItems oi ON o.OrderID = oi.OrderID INNER JOIN Catalog.Products p ON oi.ProductID = p.ProductID WHERE p.CategoryID = c.CategoryID AND o.OrderStatus = 'Cancelled') /
    NULLIF((SELECT COUNT(*) FROM Sales.Orders o INNER JOIN Sales.OrderItems oi ON o.OrderID = oi.OrderID INNER JOIN Catalog.Products p ON oi.ProductID = p.ProductID WHERE p.CategoryID = c.CategoryID), 0) * 100 AS CancelRate
FROM Catalog.Categories c;
```

#### Optimized
*Solution*: Aggregates order item counts in a single query block using conditional sums.
```sql
WITH CategoryOrderSummary AS (
    SELECT 
        p.CategoryID,
        COUNT(DISTINCT oi.OrderID) AS TotalOrders,
        COUNT(DISTINCT CASE WHEN o.OrderStatus = 'Cancelled' THEN oi.OrderID END) AS CancelledOrders
    FROM Sales.OrderItems oi
    INNER JOIN Sales.Orders o ON oi.OrderID = o.OrderID
    INNER JOIN Catalog.Products p ON oi.ProductID = p.ProductID
    GROUP BY p.CategoryID
)
SELECT 
    cat.CategoryName,
    cos.TotalOrders AS TotalCategoryOrders,
    cos.CancelledOrders,
    CAST((cos.CancelledOrders * 100.0) / NULLIF(cos.TotalOrders, 0) AS DECIMAL(5,2)) AS CancelRatePercent
FROM Catalog.Categories cat
INNER JOIN CategoryOrderSummary cos ON cat.CategoryID = cos.CategoryID
ORDER BY CancelRatePercent DESC;
```
*Optimization Explanation*: Combining the logic into conditional aggregation blocks (`COUNT(DISTINCT CASE...)`) reduces the number of joins needed. The query aggregates records in a single pass before joining with the categories table.

---

### Query 16: Customer Purchase Velocity Segmentation
**Goal**: Segment customers by the average frequency of their orders (high, medium, or low frequency).

#### Original (Unoptimized)
*Problem*: Computes order counts and date ranges using nested subqueries in the `WHERE` clause, leading to multiple scans of the orders table.
```sql
SELECT c.CustomerID, c.FirstName
FROM Sales.Customers c
WHERE (SELECT COUNT(*) FROM Sales.Orders o WHERE o.CustomerID = c.CustomerID) / 
      NULLIF(DATEDIFF(day, c.CreatedAt, (SELECT MAX(OrderDate) FROM Sales.Orders o2 WHERE o2.CustomerID = c.CustomerID)), 0) > 0.5;
```

#### Optimized
*Solution*: Calculates aggregate counts and dates in a CTE before applying the frequency filters.
```sql
WITH CustomerStats AS (
    SELECT 
        CustomerID,
        COUNT(OrderID) AS TotalOrders,
        DATEDIFF(day, MIN(OrderDate), MAX(OrderDate)) AS ActiveDaysSpan
    FROM Sales.Orders
    GROUP BY CustomerID
)
SELECT 
    c.CustomerID,
    c.FirstName,
    c.LastName,
    cs.TotalOrders,
    cs.ActiveDaysSpan,
    CASE 
        WHEN cs.TotalOrders >= 10 AND (cs.ActiveDaysSpan / NULLIF(cs.TotalOrders, 0)) <= 7 THEN 'High Frequency'
        WHEN cs.TotalOrders >= 3 AND (cs.ActiveDaysSpan / NULLIF(cs.TotalOrders, 0)) <= 30 THEN 'Medium Frequency'
        ELSE 'Low Frequency'
    END AS PurchaseVelocitySegment
FROM Sales.Customers c
INNER JOIN CustomerStats cs ON c.CustomerID = cs.CustomerID
ORDER BY cs.TotalOrders DESC;
```
*Optimization Explanation*: Grouping the aggregates inside `CustomerStats` resolves the calculations in a single pass. The query optimizer joins this pre-aggregated dataset with the customer profiles using their primary keys.

---

### Query 17: Highly Rated Products with Low Sales Volume
**Goal**: Find products with high average reviews (>4.0) but low sales volume (<5 units sold) to identify marketing opportunities.

#### Original (Unoptimized)
*Problem*: Uses correlated subqueries in the `HAVING` clause to filter by review scores and sales volumes, triggering nested loop scans.
```sql
SELECT p.ProductName
FROM Catalog.Products p
WHERE (SELECT AVG(CAST(Rating AS DECIMAL(5,2))) FROM Sales.Reviews r WHERE r.ProductID = p.ProductID) > 4.0
  AND (SELECT SUM(Quantity) FROM Sales.OrderItems oi WHERE oi.ProductID = p.ProductID) < 5;
```

#### Optimized
*Solution*: Aggregates review ratings and sales quantities in CTEs before joining them with the products table.
```sql
WITH ProductReviewsAggregate AS (
    SELECT ProductID, AVG(CAST(Rating AS DECIMAL(5,2))) AS AvgRating
    FROM Sales.Reviews
    GROUP BY ProductID
),
ProductSalesAggregate AS (
    SELECT ProductID, SUM(Quantity) AS TotalUnitsSold
    FROM Sales.OrderItems
    GROUP BY ProductID
)
SELECT 
    p.ProductID,
    p.ProductName,
    p.SKU,
    COALESCE(r.AvgRating, 0.00) AS AverageRating,
    COALESCE(s.TotalUnitsSold, 0) AS UnitsSold
FROM Catalog.Products p
LEFT JOIN ProductReviewsAggregate r ON p.ProductID = r.ProductID
LEFT JOIN ProductSalesAggregate s ON p.ProductID = s.ProductID
WHERE COALESCE(r.AvgRating, 0.00) > 4.00 
  AND COALESCE(s.TotalUnitsSold, 0) < 5
ORDER BY AverageRating DESC;
```
*Optimization Explanation*: Pre-aggregating data in CTEs reduces the join size to unique product IDs. This allows the query optimizer to perform fast hash match joins and index seeks on the product catalog.

---

### Query 18: Peak Hourly Order Density
**Goal**: Analyze transaction volume by hour of the day to plan server capacity.

#### Original (Unoptimized)
*Problem*: Uses functions on columns (`DATEPART(hour, OrderDate)`) directly in the group by clause, forcing a full scan of the orders table.
```sql
SELECT 
    DATEPART(hour, o.OrderDate) AS OrderHour,
    COUNT(o.OrderID) AS OrderCount
FROM Sales.Orders o
GROUP BY DATEPART(hour, o.OrderDate)
ORDER BY OrderCount DESC;
```

#### Optimized
*Solution*: Uses the covering index `IX_Orders_CustomerID_OrderDate_Cover` to read the date column and aggregates the hours in-memory.
```sql
SELECT 
    DATEPART(hour, OrderDate) AS OrderHour,
    COUNT(OrderID) AS TotalOrdersCount,
    SUM(TotalAmount) AS TotalRevenueGenerated
FROM Sales.Orders
GROUP BY DATEPART(hour, OrderDate)
ORDER BY TotalOrdersCount DESC;
```
*Optimization Explanation*: While `DATEPART()` is still used for grouping, the optimized query retrieves all columns (`OrderDate`, `OrderID`, `TotalAmount`) directly from the covering index `IX_Orders_CustomerID_OrderDate_Cover`, avoiding a full scan of the base `Orders` table.

---

### Query 19: Year-over-Year (YoY) Sales Growth by Category
**Goal**: Compare sales growth for each product category between 2025 and 2026.

#### Original (Unoptimized)
*Problem*: Joins `OrderItems` and `Orders` multiple times using filtered subqueries for each year, resulting in redundant table scans.
```sql
SELECT 
    c.CategoryName,
    (SELECT SUM(oi.Quantity * oi.UnitPrice) FROM Sales.OrderItems oi INNER JOIN Sales.Orders o ON oi.OrderID = o.OrderID INNER JOIN Catalog.Products p ON oi.ProductID = p.ProductID WHERE p.CategoryID = c.CategoryID AND YEAR(o.OrderDate) = 2025) AS Sales2025,
    (SELECT SUM(oi.Quantity * oi.UnitPrice) FROM Sales.OrderItems oi INNER JOIN Sales.Orders o ON oi.OrderID = o.OrderID INNER JOIN Catalog.Products p ON oi.ProductID = p.ProductID WHERE p.CategoryID = c.CategoryID AND YEAR(o.OrderDate) = 2026) AS Sales2026
FROM Catalog.Categories c;
```

#### Optimized
*Solution*: Computes annual sales totals in a single pass using conditional aggregation, then calculates the growth rate.
```sql
WITH CategoryYearlySales AS (
    SELECT 
        p.CategoryID,
        SUM(CASE WHEN o.OrderDate >= '2025-01-01' AND o.OrderDate < '2026-01-01' THEN oi.Quantity * oi.UnitPrice ELSE 0.00 END) AS Sales2025,
        SUM(CASE WHEN o.OrderDate >= '2026-01-01' AND o.OrderDate < '2027-01-01' THEN oi.Quantity * oi.UnitPrice ELSE 0.00 END) AS Sales2026
    FROM Sales.OrderItems oi
    INNER JOIN Sales.Orders o ON oi.OrderID = o.OrderID
    INNER JOIN Catalog.Products p ON oi.ProductID = p.ProductID
    WHERE o.OrderDate >= '2025-01-01' AND o.OrderDate < '2027-01-01'
    GROUP BY p.CategoryID
)
SELECT 
    c.CategoryName,
    s.Sales2025,
    s.Sales2026,
    CAST(((s.Sales2026 - s.Sales2025) / NULLIF(s.Sales2025, 0.00)) * 100 AS DECIMAL(6,2)) AS YoYGrowthPercent
FROM Catalog.Categories c
INNER JOIN CategoryYearlySales s ON c.CategoryID = s.CategoryID
ORDER BY YoYGrowthPercent DESC;
```
*Optimization Explanation*: Grouping data in a single pass using conditional aggregation (`SUM(CASE WHEN...)`) avoids scanning the `OrderItems` and `Orders` tables multiple times. Using SARGable date range filters also allows SQL Server to use the date indexes efficiently.

---

### Query 20: Running Cumulative Sales per Category
**Goal**: Calculate the running total of sales for each category over time.

#### Original (Unoptimized)
*Problem*: Uses a correlated subquery with an inequality join (`o2.OrderDate <= o.OrderDate`) to compute the running sum, resulting in $O(N^2)$ execution complexity.
```sql
SELECT 
    c.CategoryName,
    o.OrderDate,
    SUM(oi.Quantity * oi.UnitPrice) AS CurrentOrderSales,
    (
        SELECT SUM(oi2.Quantity * oi2.UnitPrice)
        FROM Sales.OrderItems oi2
        INNER JOIN Sales.Orders o2 ON oi2.OrderID = o2.OrderID
        INNER JOIN Catalog.Products p2 ON oi2.ProductID = p2.ProductID
        WHERE p2.CategoryID = p.CategoryID AND o2.OrderDate <= o.OrderDate
    ) AS CumulativeSales
FROM Catalog.Categories c
INNER JOIN Catalog.Products p ON c.CategoryID = p.CategoryID
INNER JOIN Sales.OrderItems oi ON p.ProductID = oi.ProductID
INNER JOIN Sales.Orders o ON oi.OrderID = o.OrderID
GROUP BY c.CategoryName, p.CategoryID, o.OrderDate, o.OrderID
ORDER BY c.CategoryName, o.OrderDate;
```

#### Optimized
*Solution*: Computes the running total using the `SUM() OVER (PARTITION BY ... ORDER BY ...)` window function.
```sql
WITH CategoryDailySales AS (
    SELECT 
        p.CategoryID,
        c.CategoryName,
        CAST(o.OrderDate AS DATE) AS SalesDate,
        SUM(oi.Quantity * oi.UnitPrice) AS DailySales
    FROM Sales.OrderItems oi
    INNER JOIN Sales.Orders o ON oi.OrderID = o.OrderID
    INNER JOIN Catalog.Products p ON oi.ProductID = p.ProductID
    INNER JOIN Catalog.Categories c ON p.CategoryID = c.CategoryID
    GROUP BY p.CategoryID, c.CategoryName, CAST(o.OrderDate AS DATE)
)
SELECT 
    CategoryName,
    SalesDate,
    DailySales,
    SUM(DailySales) OVER (
        PARTITION BY CategoryID 
        ORDER BY SalesDate 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS CumulativeSales
FROM CategoryDailySales
ORDER BY CategoryName, SalesDate;
```
*Optimization Explanation*: The unoptimized query recalculates the running sum from the beginning for every row, resulting in quadratic execution complexity. Using the window function `SUM() OVER (...)` with a defined frame (`ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`) allows SQL Server to calculate the running total in a single pass.
