// ============================================================================
// PROJECT: SmartMart Backend
// FILE: middlewares/error-handler.js
// DESCRIPTION: Global Express catch-all error handling middleware
// ============================================================================

const Logger = require('../utils/logger');
const DatabaseError = require('../utils/database-error');

module.exports = (err, req, res, next) => {
    // 1. Identify if error is a mapped DatabaseError
    let customError = err;

    if (!(err instanceof DatabaseError)) {
        // If not, evaluate if it is a database driver exception that requires parsing
        if (err.number || err.message.includes('SQL')) {
            customError = DatabaseError.parse(err);
        } else {
            // General application runtime error
            customError = {
                message: err.message || 'An unexpected server error occurred.',
                statusCode: err.status || 500
            };
        }
    }

    const userID = req.user ? req.user.userID : null;
    const action = 'API_REQUEST_ERROR';

    // 2. Audit exception to console and database Logs
    Logger.error(
        `API exception caught. Status: ${customError.statusCode}. Message: ${customError.message}`,
        action,
        userID
    );

    // 3. Return JSON error packet to client
    res.status(customError.statusCode).json({
        success: false,
        message: customError.message,
        // Include stack trace only if running in development mode
        stack: process.env.NODE_ENV === 'development' ? err.stack : undefined
    });
};
