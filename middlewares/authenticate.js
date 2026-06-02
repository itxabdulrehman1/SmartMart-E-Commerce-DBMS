// ============================================================================
// PROJECT: SmartMart Backend
// FILE: middlewares/authenticate.js
// DESCRIPTION: Authentication middleware extracting and verifying JWT session tokens
// ============================================================================

const jwt = require('jsonwebtoken');
const jwtConfig = require('../config/jwt');

module.exports = (req, res, next) => {
    // 1. Extract Bearer token from Authorization headers
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1]; // Splits 'Bearer <token>'

    if (!token) {
        return res.status(401).json({
            success: false,
            message: 'Access denied. No session token provided in authorization header.'
        });
    }

    try {
        // 2. Decode and verify validity of session token key signatures
        const decoded = jwt.verify(token, jwtConfig.secret);
        
        // 3. Attach user payload variables (userID, username, roles, customerID) to requests
        req.user = decoded;
        
        next();
    } catch (err) {
        res.status(403).json({
            success: false,
            message: 'Access denied. Invalid or expired session token.'
        });
    }
};
