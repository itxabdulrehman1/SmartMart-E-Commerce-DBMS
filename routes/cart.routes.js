// ============================================================================
// PROJECT: SmartMart Backend
// FILE: routes/cart.routes.js
// DESCRIPTION: Routing paths for Customer Shopping Cart modifications
// ============================================================================

const express = require('express');
const router = express.Router();
const CartController = require('../controllers/cart.controller');
const authenticate = require('../middlewares/authenticate');

// Enforce authentication middleware across all cart routes
router.use(authenticate);

router.get('/', CartController.getCart);
router.post('/', CartController.addToCart);
router.put('/', CartController.updateQuantity);
router.delete('/:productId', CartController.removeFromCart);

module.exports = router;
