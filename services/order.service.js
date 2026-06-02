// ============================================================================
// PROJECT: SmartMart Backend
// FILE: services/order.service.js
// DESCRIPTION: Service layer coordinating order workflows, checkout, and payments
// ============================================================================

const OrderRepository = require('../repositories/order.repository');
const CartRepository = require('../repositories/cart.repository');
const Logger = require('../utils/logger');

class OrderService {
    /**
     * Converts a customer's active shopping cart into a placed, paid order.
     * @param {number} customerID
     * @param {string} shippingAddress
     * @returns {Promise<object>} - Checkout transaction summary
     */
    static async checkout(customerID, shippingAddress) {
        // 1. Fetch current shopping cart contents
        const cartItems = await CartRepository.getCartItems(customerID);
        if (!cartItems || cartItems.length === 0) {
            throw new Error('Your shopping cart is empty.');
        }

        // Map items format for TVP ingestion
        const orderItems = cartItems.map(item => ({
            productID: item.ProductID,
            quantity: item.Quantity,
            discount: 0.00 // Adjust if coupons are implemented
        }));

        // 2. Insert order header/lines and deduct stock via transaction-locked procedure
        const newOrderID = await OrderRepository.placeOrder(customerID, shippingAddress, orderItems);

        // 3. Simulate payment transaction against simulated payment gateway
        const subTotal = cartItems.reduce((sum, item) => sum + item.LineTotal, 0);
        const taxAmount = subTotal * 0.08;
        const shippingCost = 10.00;
        const totalAmount = subTotal + taxAmount + shippingCost;

        // Perform payment authorization check
        const paymentReference = 'TXN-REF-' + Date.now() + '-' + Math.floor(Math.random() * 1000);
        let paymentStatus = 'Success';
        
        try {
            // Assume payments process successfully for seeding; can simulate random fails if desired
            await OrderRepository.recordPayment(newOrderID, 'CreditCard', paymentReference, totalAmount, 'Success');
            await OrderRepository.updateOrderStatus(newOrderID, 'Paid');
            Logger.info(`Payment recorded. OrderID: ${newOrderID}. Ref: ${paymentReference}`, 'ORDER_PAYMENT_SUCCESS', null, 'Sales.Payments', newOrderID);
        } catch (payErr) {
            paymentStatus = 'Failed';
            await OrderRepository.recordPayment(newOrderID, 'CreditCard', paymentReference, totalAmount, 'Failed');
            Logger.error(`Payment failed for OrderID: ${newOrderID}. Error: ${payErr.message}`, 'ORDER_PAYMENT_FAIL', null, 'Sales.Payments', newOrderID);
        }

        // 4. Clear shopping cart
        await CartRepository.clearCart(customerID);

        return {
            orderID: newOrderID,
            totalAmount,
            paymentStatus,
            paymentReference
        };
    }

    /**
     * Cancels an order, returning allocated products back to inventory.
     * @param {number} orderID
     * @param {number} customerID - Validates ownership of targeted cancellation
     * @returns {Promise<void>}
     */
    static async cancelOrder(orderID, customerID) {
        // Enforce boundary check: Verify order customer matches requester (skip check for Admin/Managers)
        const orderCustomerID = await OrderRepository.getOrderCustomerID(orderID);
        if (!orderCustomerID) {
            throw new Error('Order not found.');
        }

        if (orderCustomerID !== customerID) {
            throw new Error('Unauthorized to cancel this order.');
        }

        // Trigger database cancellation procedure
        await OrderRepository.cancelOrder(orderID);
    }

    /**
     * Compiles data to build invoices.
     * @param {number} orderID
     * @returns {Promise<object>}
     */
    static async getInvoiceData(orderID) {
        return await OrderRepository.generateInvoice(orderID);
    }

    /**
     * Retrieves previous order records for a customer.
     * @param {number} customerID
     * @returns {Promise<object[]>}
     */
    static async getCustomerOrders(customerID) {
        return await OrderRepository.getCustomerOrders(customerID);
    }

    /**
     * Deletes an order from history after validating customer ownership.
     * @param {number} orderID
     * @param {number} customerID
     */
    static async deleteOrder(orderID, customerID) {
        const orderCustomerID = await OrderRepository.getOrderCustomerID(orderID);
        if (!orderCustomerID) {
            throw new Error('Order not found.');
        }

        if (orderCustomerID !== customerID) {
            throw new Error('Unauthorized to delete this order.');
        }

        await OrderRepository.deleteOrder(orderID);
        Logger.info(`Order deleted. OrderID: ${orderID} by CustomerID: ${customerID}`, 'ORDER_DELETED', null, 'Sales.Orders', orderID);
    }
}

module.exports = OrderService;
