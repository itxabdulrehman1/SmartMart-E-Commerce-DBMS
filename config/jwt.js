// ============================================================================
// PROJECT: SmartMart Backend
// FILE: config/jwt.js
// DESCRIPTION: JWT Configuration Secrets and Expiration Parameters
// ============================================================================

module.exports = {
    // Falls back to a default secret key if the environment variable is not defined
    secret: process.env.JWT_SECRET || 'smartmart_super_secure_secret_key_2026_dbms',
    // Expiration duration for client tokens (e.g., 24 hours)
    expiresIn: process.env.JWT_EXPIRES_IN || '24h'
};
