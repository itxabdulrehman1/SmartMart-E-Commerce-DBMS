// ============================================================================
// PROJECT: SmartMart Backend
// FILE: middlewares/authorize.js
// DESCRIPTION: Role Authorization middleware validating database user groups
// ============================================================================

/**
 * Authorization middleware.
 * @param {string[]} allowedRoles - Array of roles permitted to access this route
 */
module.exports = (allowedRoles = []) => {
    return (req, res, next) => {
        // Enforce array conversion if a single string is passed
        if (typeof allowedRoles === 'string') {
            allowedRoles = [allowedRoles];
        }

        if (!req.user || !req.user.roles) {
            return res.status(401).json({
                success: false,
                message: 'Unauthorized access. Role permissions not found.'
            });
        }

        // Verify if user's roles intersect with the allowed roles array
        const hasPermission = req.user.roles.some(role => allowedRoles.includes(role));

        if (!hasPermission) {
            return res.status(403).json({
                success: false,
                message: 'Access denied. You do not possess the required privileges for this action.'
            });
        }

        next();
    };
};
