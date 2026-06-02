// ============================================================================
// PROJECT: SmartMart Backend
// FILE: repositories/product.repository.js
// DESCRIPTION: Data Access Object for Catalog.Products, Categories, and Inventory
// ============================================================================

const { BaseRepository, sql } = require('./base.repository');
const { poolPromise } = require('../config/db');

class ProductRepository extends BaseRepository {
    /**
     * Lists active catalog products using the view.
     * @param {number|null} categoryID
     * @returns {Promise<object[]>}
     */
    static async getActiveProducts(categoryID = null) {
        let query = `
            SELECT ProductID, CategoryID, CategoryName, ProductName, SKU, Price, DiscountPrice, Description, JSONAttributes
            FROM Catalog.vw_ActiveProductCatalog
        `;
        const params = {};
        
        if (categoryID) {
            query += ` WHERE CategoryID = @CategoryID`;
            params.CategoryID = { type: sql.Int, value: categoryID };
        }
        
        const result = await this.executeQuery(query, params);
        return result.recordset;
    }

    /**
     * Finds a single product by ID.
     * @param {number} productID
     * @returns {Promise<object|null>}
     */
    static async getProductById(productID) {
        const query = `
            SELECT p.ProductID, p.CategoryID, p.ProductName, p.SKU, p.Price, p.DiscountPrice, p.Description, p.JSONAttributes, inv.StockLevel
            FROM Catalog.Products p
            LEFT JOIN Catalog.Inventory inv ON p.ProductID = inv.ProductID
            WHERE p.ProductID = @ProductID AND p.IsDiscontinued = 0
        `;
        const result = await this.executeQuery(query, {
            ProductID: { type: sql.Int, value: productID }
        });
        return result.recordset[0] || null;
    }

    /**
     * Lists all category structures.
     * @returns {Promise<object[]>}
     */
    static async getAllCategories() {
        const query = `SELECT CategoryID, CategoryName, ParentCategoryID FROM Catalog.Categories`;
        const result = await this.executeQuery(query);
        return result.recordset;
    }

    /**
     * Invokes sp_AddProduct to register a new item in the catalog.
     * @param {object} product - CategoryID, ProductName, SKU, Price, DiscountPrice, Description, JSONAttributes, WarehouseLocation
     * @returns {Promise<number>} - New ProductID
     */
    static async addProduct(product) {
        const pool = await poolPromise;
        const request = pool.request();
        
        const result = await request
            .input('CategoryID', sql.Int, product.categoryID)
            .input('ProductName', sql.NVarChar(150), product.productName)
            .input('SKU', sql.VarChar(50), product.sku)
            .input('Price', sql.Decimal(12, 2), product.price)
            .input('DiscountPrice', sql.Decimal(12, 2), product.discountPrice || null)
            .input('Description', sql.NVarChar(sql.MAX), product.description || null)
            .input('JSONAttributes', sql.VarChar(sql.MAX), product.jsonAttributes ? JSON.stringify(product.jsonAttributes) : null)
            .input('WarehouseLocation', sql.VarChar(50), product.warehouseLocation)
            .output('OutProductID', sql.Int)
            .execute('Catalog.sp_AddProduct');
            
        return result.output.OutProductID;
    }

    /**
     * Invokes Catalog.sp_UpdateInventory to adjust stock levels.
     * @param {number} productID
     * @param {number} quantityChange
     * @param {string} reason
     * @returns {Promise<void>}
     */
    static async updateStock(productID, quantityChange, reason) {
        const pool = await poolPromise;
        await pool.request()
            .input('ProductID', sql.Int, productID)
            .input('QuantityChange', sql.Int, quantityChange)
            .input('Reason', sql.VarChar(150), reason)
            .execute('Catalog.sp_UpdateInventory');
    }
}

module.exports = ProductRepository;
