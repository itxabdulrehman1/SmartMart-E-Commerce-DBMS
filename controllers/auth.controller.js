// ============================================================================
// PROJECT: SmartMart Backend
// FILE: controllers/auth.controller.js
// DESCRIPTION: Auth controller responding to registration and login operations
// ============================================================================

const AuthService = require('../services/auth.service');

class AuthController {
    /**
     * POST /api/auth/register
     */
    static async register(req, res, next) {
        try {
            const { username, email, password, firstName, lastName, phone, billingAddress, shippingAddress } = req.body;
            
            const newUserID = await AuthService.register(
                { username, email, password },
                { firstName, lastName, phone, billingAddress, shippingAddress }
            );

            res.status(211).json({
                success: true,
                message: 'User account and customer profile created successfully.',
                data: { userID: newUserID }
            });
        } catch (err) {
            next(err);
        }
    }

    /**
     * POST /api/auth/login
     */
    static async login(req, res, next) {
        try {
            const { username, password } = req.body;
            const result = await AuthService.login(username, password);

            res.status(200).json({
                success: true,
                message: 'Authentication successful.',
                data: result
            });
        } catch (err) {
            res.status(401).json({
                success: false,
                message: err.message || 'Authentication failed.'
            });
        }
    }
}

module.exports = AuthController;
