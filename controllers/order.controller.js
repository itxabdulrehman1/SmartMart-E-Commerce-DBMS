// ============================================================================
// PROJECT: SmartMart Backend
// FILE: controllers/order.controller.js
// DESCRIPTION: Controller handling checkouts, cancellations, and invoice compiles
// ============================================================================

const OrderService = require('../services/order.service');

class OrderController {
    /**
     * POST /api/orders/checkout
     */
    static async checkout(req, res, next) {
        try {
            const customerID = req.user.customerID;
            const { shippingAddress } = req.body;

            if (!customerID) {
                return res.status(400).json({ success: false, message: 'User does not have an associated Customer Profile.' });
            }

            const result = await OrderService.checkout(customerID, shippingAddress);
            res.status(201).json({
                success: true,
                message: 'Order checked out and processed successfully.',
                data: result
            });
        } catch (err) {
            next(err);
        }
    }

    /**
     * POST /api/orders/:id/cancel
     */
    static async cancelOrder(req, res, next) {
        try {
            const orderID = parseInt(req.params.id, 10);
            const customerID = req.user.customerID;

            // Trigger order cancellation (which restores stock in database)
            await OrderService.cancelOrder(orderID, customerID);

            res.status(200).json({
                success: true,
                message: 'Order successfully cancelled. Quantities returned to stock.'
            });
        } catch (err) {
            next(err);
        }
    }

    /**
     * GET /api/orders/history
     */
    static async getOrderHistory(req, res, next) {
        try {
            const customerID = req.user.customerID;
            if (!customerID) {
                return res.status(400).json({ success: false, message: 'User does not have an associated Customer Profile.' });
            }

            const orders = await OrderService.getCustomerOrders(customerID);
            res.status(200).json({ success: true, data: orders });
        } catch (err) {
            next(err);
        }
    }

    /**
     * GET /api/orders/:id/invoice
     */
    static async getInvoice(req, res, next) {
        try {
            const orderID = parseInt(req.params.id, 10);
            const invoiceData = await OrderService.getInvoiceData(orderID);

            if (!invoiceData.header) {
                return res.status(404).json({ success: false, message: 'Invoice not found.' });
            }

            res.status(200).json({ success: true, data: invoiceData });
        } catch (err) {
            next(err);
        }
    }

    /**
     * DELETE /api/orders/:id
     */
    static async deleteOrder(req, res, next) {
        try {
            const orderID = parseInt(req.params.id, 10);
            const customerID = req.user.customerID;

            if (!customerID) {
                return res.status(400).json({ success: false, message: 'User does not have an associated Customer Profile.' });
            }

            await OrderService.deleteOrder(orderID, customerID);
            res.status(200).json({
                success: true,
                message: 'Order successfully deleted from history.'
            });
        } catch (err) {
            next(err);
        }
    }
}

module.exports = OrderController;
