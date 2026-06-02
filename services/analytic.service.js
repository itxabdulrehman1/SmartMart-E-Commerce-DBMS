// ============================================================================
// PROJECT: SmartMart Backend
// FILE: services/analytic.service.js
// DESCRIPTION: Service layer executing multi-dimensional analytical queries for dashboards
// ============================================================================

const { BaseRepository, sql } = require('../repositories/base.repository');
const { poolPromise } = require('../config/db');

class AnalyticService {
    /**
     * Aggregates various metrics for the executive dashboard panel.
     * @returns {Promise<object>} - Compilation of analytical data sets
     */
    static async getDashboardMetrics() {
        const pool = await poolPromise;
        
        // 1. Get Top Selling Products (Stored Procedure)
        const topProductsResult = await pool.request()
            .input('TopN', sql.Int, 5)
            .execute('Catalog.sp_TopSellingProducts');
        const topProducts = topProductsResult.recordset;

        // 2. Fetch Month-over-Month Sales Growth (Optimized Query 1)
        const momGrowthQuery = `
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
        `;
        const growthResult = await this.executeQuery(momGrowthQuery);
        const monthlyGrowth = growthResult.recordset;

        // 3. Fetch Category Sales Contribution (Optimized Query 5)
        const categoryContribQuery = `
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
        `;
        const contribResult = await this.executeQuery(categoryContribQuery);
        const categoryContribution = contribResult.recordset;

        // 4. Fetch Peak Hourly Order Density (Optimized Query 18)
        const hourlyDensityQuery = `
            SELECT 
                DATEPART(hour, OrderDate) AS OrderHour,
                COUNT(OrderID) AS TotalOrdersCount,
                SUM(TotalAmount) AS TotalRevenueGenerated
            FROM Sales.Orders
            GROUP BY DATEPART(hour, OrderDate)
        `;
        const hourlyResult = await this.executeQuery(hourlyDensityQuery);
        const hourlyDensity = hourlyResult.recordset;

        return {
            topProducts,
            monthlyGrowth,
            categoryContribution,
            hourlyDensity
        };
    }
}

// Inherit BaseRepository query executor
Object.assign(AnalyticService, BaseRepository);

module.exports = AnalyticService;
