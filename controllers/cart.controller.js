// ============================================================================
// PROJECT: SmartMart Backend
// FILE: controllers/cart.controller.js
// DESCRIPTION: Controller handling shopping cart items additions, updates, and deletes
// ============================================================================

const CartRepository = require('../repositories/cart.repository');

class CartController {
    /**
     * GET /api/cart
     */
    static async getCart(req, res, next) {
        try {
            const customerID = req.user.customerID;
            if (!customerID) {
                return res.status(400).json({ success: false, message: 'User does not have an associated Customer Profile.' });
            }

            const items = await CartRepository.getCartItems(customerID);
            res.status(200).json({ success: true, data: items });
        } catch (err) {
            next(err);
        }
    }

    /**
     * POST /api/cart
     */
    static async addToCart(req, res, next) {
        try {
            const customerID = req.user.customerID;
            const { productID, quantity } = req.body;

            if (!customerID) {
                return res.status(400).json({ success: false, message: 'User does not have an associated Customer Profile.' });
            }

            await CartRepository.addToCart(customerID, productID, quantity);
            res.status(200).json({ success: true, message: 'Item successfully added to shopping cart.' });
        } catch (err) {
            next(err);
        }
    }

    /**
     * PUT /api/cart
     */
    static async updateQuantity(req, res, next) {
        try {
            const customerID = req.user.customerID;
            const { productID, quantity } = req.body;

            if (!customerID) {
                return res.status(400).json({ success: false, message: 'User does not have an associated Customer Profile.' });
            }

            await CartRepository.updateQuantity(customerID, productID, quantity);
            res.status(200).json({ success: true, message: 'Cart item quantity updated.' });
        } catch (err) {
            next(err);
        }
    }

    /**
     * DELETE /api/cart/:productId
     */
    static async removeFromCart(req, res, next) {
        try {
            const customerID = req.user.customerID;
            const productID = parseInt(req.params.productId, 10);

            if (!customerID) {
                return res.status(400).json({ success: false, message: 'User does not have an associated Customer Profile.' });
            }

            await CartRepository.removeFromCart(customerID, productID);
            res.status(200).json({ success: true, message: 'Item removed from shopping cart.' });
        } catch (err) {
            next(err);
        }
    }
}

module.exports = CartController;
