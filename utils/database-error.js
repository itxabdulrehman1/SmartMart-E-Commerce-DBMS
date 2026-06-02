// ============================================================================
// PROJECT: SmartMart Backend
// FILE: utils/database-error.js
// DESCRIPTION: Helper class to parse SQL Server errors to client messages
// ============================================================================

class DatabaseError extends Error {
    constructor(message, statusCode, sqlNumber = null) {
        super(message);
        this.statusCode = statusCode;
        this.sqlNumber = sqlNumber;
        Error.captureStackTrace(this, this.constructor);
    }

    /**
     * Parses standard SQL Server engine error codes and returns a structured DatabaseError.
     * @param {Error} err - The raw error thrown by the mssql driver
     * @returns {DatabaseError}
     */
    static parse(err) {
        if (!err.number) {
            return new DatabaseError(err.message || 'An unexpected database error occurred.', 500);
        }

        const sqlNumber = err.number;
        let message = 'A database constraint violation occurred.';
        let statusCode = 400;

        switch (sqlNumber) {
            case 2627: // Unique Constraint violation
            case 2601: // Unique Index violation
                message = 'Duplicate record found. The value provided already exists.';
                statusCode = 409; // Conflict
                break;
            case 547:  // Foreign Key / Check Constraint violation
                if (err.message.includes('FOREIGN KEY')) {
                    message = 'Referential integrity violation. Referenced record does not exist or has active links.';
                } else if (err.message.includes('CHECK')) {
                    message = 'Input data validation failed. One or more field boundaries were breached.';
                }
                break;
            case 50001: // PlaceOrder - Customer not found
            case 50002: // PlaceOrder - Empty items
            case 50003: // PlaceOrder - Insufficient stock
            case 50004: // CancelOrder - Order not found
            case 50005: // CancelOrder - Order cannot be cancelled
            case 50006: // AddProduct - SKU exists
            case 50007: // AddProduct - Category not found
            case 50008: // UpdateInventory - Product not found
            case 50009: // UpdateInventory - Negative stock
                // Custom user-defined exception codes raised in stored procedures
                message = err.message;
                statusCode = 400;
                break;
            default:
                message = `Database query execution failed (SQL Error Code: ${sqlNumber}).`;
                statusCode = 500;
                break;
        }

        return new DatabaseError(message, statusCode, sqlNumber);
    }
}

module.exports = DatabaseError;
