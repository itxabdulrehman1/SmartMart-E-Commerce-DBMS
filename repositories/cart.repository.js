// ============================================================================
// PROJECT: SmartMart Backend
// FILE: repositories/cart.repository.js
// DESCRIPTION: Data Access Object for Sales.ShoppingCarts table
// ============================================================================

const { BaseRepository, sql } = require('./base.repository');

class CartRepository extends BaseRepository {
    /**
     * Retrieves all items in a customer's shopping cart.
     * @param {number} customerID
     * @returns {Promise<object[]>}
     */
    static async getCartItems(customerID) {
        const query = `
            SELECT sc.CartID, sc.ProductID, p.ProductName, p.SKU, 
                   COALESCE(p.DiscountPrice, p.Price) AS ActiveUnitPrice, sc.Quantity,
                   (sc.Quantity * COALESCE(p.DiscountPrice, p.Price)) AS LineTotal
            FROM Sales.ShoppingCarts sc
            INNER JOIN Catalog.Products p ON sc.ProductID = p.ProductID
            WHERE sc.CustomerID = @CustomerID
        `;
        const result = await this.executeQuery(query, {
            CustomerID: { type: sql.Int, value: customerID }
        });
        return result.recordset;
    }

    /**
     * Adds an item to the shopping cart, or increments quantity if it exists.
     * @param {number} customerID
     * @param {number} productID
     * @param {number} quantity
     * @returns {Promise<void>}
     */
    static async addToCart(customerID, productID, quantity) {
        // Uses UPSERT logic compatible with SQL Server 2014 via IF EXISTS
        const query = `
            IF EXISTS (SELECT 1 FROM Sales.ShoppingCarts WHERE CustomerID = @CustomerID AND ProductID = @ProductID)
            BEGIN
                UPDATE Sales.ShoppingCarts 
                SET Quantity = Quantity + @Quantity 
                WHERE CustomerID = @CustomerID AND ProductID = @ProductID
            END
            ELSE
            BEGIN
                INSERT INTO Sales.ShoppingCarts (CustomerID, ProductID, Quantity, AddedAt)
                VALUES (@CustomerID, @ProductID, @Quantity, GETDATE())
            END
        `;
        await this.executeQuery(query, {
            CustomerID: { type: sql.Int, value: customerID },
            ProductID: { type: sql.Int, value: productID },
            Quantity: { type: sql.Int, value: quantity }
        });
    }

    /**
     * Updates the exact quantity of a cart item.
     * @param {number} customerID
     * @param {number} productID
     * @param {number} quantity
     * @returns {Promise<void>}
     */
    static async updateQuantity(customerID, productID, quantity) {
        const query = `
            UPDATE Sales.ShoppingCarts 
            SET Quantity = @Quantity 
            WHERE CustomerID = @CustomerID AND ProductID = @ProductID
        `;
        await this.executeQuery(query, {
            CustomerID: { type: sql.Int, value: customerID },
            ProductID: { type: sql.Int, value: productID },
            Quantity: { type: sql.Int, value: quantity }
        });
    }

    /**
     * Removes a single product line from the customer's cart.
     * @param {number} customerID
     * @param {number} productID
     * @returns {Promise<void>}
     */
    static async removeFromCart(customerID, productID) {
        const query = `
            DELETE FROM Sales.ShoppingCarts 
            WHERE CustomerID = @CustomerID AND ProductID = @ProductID
        `;
        await this.executeQuery(query, {
            CustomerID: { type: sql.Int, value: customerID },
            ProductID: { type: sql.Int, value: productID }
        });
    }

    /**
     * Clears all items in a customer's cart (typically after successful checkout).
     * @param {number} customerID
     * @returns {Promise<void>}
     */
    static async clearCart(customerID) {
        const query = `
            DELETE FROM Sales.ShoppingCarts 
            WHERE CustomerID = @CustomerID
        `;
        await this.executeQuery(query, {
            CustomerID: { type: sql.Int, value: customerID }
        });
    }
}

module.exports = CartRepository;
