// ============================================================================
// PROJECT: SmartMart Backend
// FILE: routes/order.routes.js
// DESCRIPTION: Routing paths for Order Processing, cancellations, and invoices
// ============================================================================

const express = require('express');
const router = express.Router();
const OrderController = require('../controllers/order.controller');
const authenticate = require('../middlewares/authenticate');
const Validator = require('../middlewares/validator');

// Enforce authentication across all order actions
router.use(authenticate);

router.post('/checkout', Validator.validateCheckout, OrderController.checkout);
router.post('/:id/cancel', OrderController.cancelOrder);
router.get('/history', OrderController.getOrderHistory);
router.get('/:id/invoice', OrderController.getInvoice);
router.delete('/:id', OrderController.deleteOrder);

module.exports = router;
