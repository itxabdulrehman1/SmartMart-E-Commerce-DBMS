// ============================================================================
// PROJECT: SmartMart Backend
// FILE: middlewares/validator.js
// DESCRIPTION: Request payload validator middleware
// ============================================================================

class Validator {
    /**
     * Validates registration payloads.
     */
    static validateRegister(req, res, next) {
        const { username, email, password, firstName, lastName, billingAddress, shippingAddress } = req.body;
        const required = { username, email, password, firstName, lastName, billingAddress, shippingAddress };
        
        const missing = Object.keys(required).filter(key => !required[key]);
        if (missing.length > 0) {
            return res.status(400).json({
                success: false,
                message: `Validation failed. Missing required fields: ${missing.join(', ')}`
            });
        }
        
        next();
    }

    /**
     * Validates login payloads.
     */
    static validateLogin(req, res, next) {
        const { username, password } = req.body;
        if (!username || !password) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed. Username and password are required.'
            });
        }
        next();
    }

    /**
     * Validates product creation inputs.
     */
    static validateProduct(req, res, next) {
        const { categoryID, productName, sku, price, warehouseLocation } = req.body;
        const required = { categoryID, productName, sku, price, warehouseLocation };

        const missing = Object.keys(required).filter(key => !required[key]);
        if (missing.length > 0) {
            return res.status(400).json({
                success: false,
                message: `Validation failed. Missing required product fields: ${missing.join(', ')}`
            });
        }

        if (parseFloat(price) <= 0) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed. Product price must be greater than zero.'
            });
        }

        next();
    }

    /**
     * Validates checkout parameter listings.
     */
    static validateCheckout(req, res, next) {
        const { shippingAddress } = req.body;
        if (!shippingAddress) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed. Shipping address is required for checkout.'
            });
        }
        next();
    }
}

module.exports = Validator;
