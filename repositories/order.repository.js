// ============================================================================
// PROJECT: SmartMart Backend
// FILE: repositories/order.repository.js
// DESCRIPTION: Data Access Object for Orders, OrderItems, Payments, and Procedures
// ============================================================================

const { BaseRepository, sql } = require('./base.repository');
const { poolPromise } = require('../config/db');

class OrderRepository extends BaseRepository {
    /**
     * Places a customer order by invoking the TVP-enabled stored procedure.
     * @param {number} customerID
     * @param {string} shippingAddress
     * @param {object[]} items - Array of { productID, quantity, discount }
     * @returns {Promise<number>} - New OrderID
     */
    static async placeOrder(customerID, shippingAddress, items) {
        const pool = await poolPromise;
        const request = pool.request();
        
        // 1. Declare and construct the Table-Valued Parameter (TVP) matching T-SQL Sales.OrderItemType
        const tvpTable = new sql.Table('Sales.OrderItemType');
        tvpTable.columns.add('ProductID', sql.Int, { nullable: false });
        tvpTable.columns.add('Quantity', sql.Int, { nullable: false });
        tvpTable.columns.add('Discount', sql.Decimal(5, 2), { nullable: false });
        
        // Populate rows
        items.forEach(item => {
            tvpTable.rows.add(
                item.productID, 
                item.quantity, 
                parseFloat(item.discount || 0.00)
            );
        });

        // 2. Bind inputs and execute stored procedure
        const result = await request
            .input('CustomerID', sql.Int, customerID)
            .input('ShippingAddress', sql.NVarChar(500), shippingAddress)
            .input('Items', tvpTable)
            .output('OutOrderID', sql.Int)
            .execute('Sales.sp_PlaceOrder');
            
        return result.output.OutOrderID;
    }

    /**
     * Records a payment transaction log inside the database.
     * @param {number} orderID
     * @param {string} method - 'CreditCard', 'PayPal', etc.
     * @param {string} reference - Gateway reference token
     * @param {number} amount - Amount transacted
     * @param {string} status - 'Success', 'Failed'
     * @returns {Promise<void>}
     */
    static async recordPayment(orderID, method, reference, amount, status) {
        const query = `
            INSERT INTO Sales.Payments (OrderID, PaymentMethod, TransactionReference, AmountPaid, PaymentStatus, PaymentDate)
            VALUES (@OrderID, @PaymentMethod, @TransactionReference, @AmountPaid, @PaymentStatus, GETDATE())
        `;
        await this.executeQuery(query, {
            OrderID: { type: sql.Int, value: orderID },
            PaymentMethod: { type: sql.VarChar(50), value: method },
            TransactionReference: { type: sql.VarChar(100), value: reference },
            AmountPaid: { type: sql.Decimal(12, 2), value: amount },
            PaymentStatus: { type: sql.VarChar(20), value: status }
        });
    }

    /**
     * Updates an order status (e.g. locks status directly).
     * @param {number} orderID
     * @param {string} status
     * @returns {Promise<void>}
     */
    static async updateOrderStatus(orderID, status) {
        const query = `
            UPDATE Sales.Orders 
            SET OrderStatus = @OrderStatus 
            WHERE OrderID = @OrderID
        `;
        await this.executeQuery(query, {
            OrderID: { type: sql.Int, value: orderID },
            OrderStatus: { type: sql.VarChar(20), value: status }
        });
    }

    /**
     * Gets the customer ID associated with an order.
     * @param {number} orderID
     * @returns {Promise<number|null>}
     */
    static async getOrderCustomerID(orderID) {
        const pool = await poolPromise;
        const result = await pool.request()
            .input('OrderID', sql.Int, orderID)
            .query('SELECT CustomerID FROM Sales.Orders WHERE OrderID = @OrderID');
        return result.recordset[0]?.CustomerID || null;
    }

    /**
     * Invokes sp_CancelOrder to cancel an order and restore inventory.
     * @param {number} orderID
     * @returns {Promise<void>}
     */
    static async cancelOrder(orderID) {
        const pool = await poolPromise;
        await pool.request()
            .input('OrderID', sql.Int, orderID)
            .execute('Sales.sp_CancelOrder');
    }

    /**
     * Invokes sp_GenerateInvoice which returns two separate result sets.
     * @param {number} orderID
     * @returns {Promise<object>} - { invoiceHeader, invoiceItems }
     */
    static async generateInvoice(orderID) {
        const pool = await poolPromise;
        const result = await pool.request()
            .input('OrderID', sql.Int, orderID)
            .execute('Sales.sp_GenerateInvoice');
            
        return {
            header: result.recordsets[0][0] || null,
            items: result.recordsets[1] || []
        };
    }

    /**
     * Invokes sp_GetCustomerOrders to fetch customer orders.
     * @param {number} customerID
     * @returns {Promise<object[]>}
     */
    static async getCustomerOrders(customerID) {
        const pool = await poolPromise;
        const result = await pool.request()
            .input('CustomerID', sql.Int, customerID)
            .execute('Sales.sp_GetCustomerOrders');
            
        return result.recordset;
    }

    /**
     * Deletes an order and its associated payments/items within a transaction.
     * @param {number} orderID
     * @returns {Promise<void>}
     */
    static async deleteOrder(orderID) {
        const pool = await poolPromise;
        const transaction = new sql.Transaction(pool);
        try {
            await transaction.begin();
            
            // Delete payments
            const payRequest = new sql.Request(transaction);
            payRequest.input('OrderID', sql.Int, orderID);
            await payRequest.query(`DELETE FROM Sales.Payments WHERE OrderID = @OrderID`);
            
            // Delete order (cascades to OrderItems)
            const orderRequest = new sql.Request(transaction);
            orderRequest.input('OrderID', sql.Int, orderID);
            await orderRequest.query(`DELETE FROM Sales.Orders WHERE OrderID = @OrderID`);
            
            await transaction.commit();
        } catch (err) {
            await transaction.rollback();
            throw err;
        }
    }
}

module.exports = OrderRepository;
