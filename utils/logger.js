// ============================================================================
// PROJECT: SmartMart Backend
// FILE: utils/logger.js
// DESCRIPTION: Utility logger mapping application logs to Audit.AuditLogs in DB
// ============================================================================

const { poolPromise, sql } = require('../config/db');

class Logger {
    /**
     * Helper to write an audit entry directly into the SQL Server 2014 database.
     * @param {string} severity - 'INFO', 'WARN', 'ERROR', 'FATAL'
     * @param {number|null} userID - The ID of the authenticated user triggering the event
     * @param {string} action - Action identifier (e.g. 'USER_LOGIN', 'CHECKOUT_FAIL')
     * @param {string} table - Database table name targeted
     * @param {number|null} recordID - Row Primary Key targeted
     * @param {string} message - Explanatory details
     */
    static async log(severity, userID, action, table, recordID, message) {
        try {
            const pool = await poolPromise;
            await pool.request()
                .input('LogSeverity', sql.VarChar(10), severity)
                .input('UserID', sql.Int, userID)
                .input('ActionPerformed', sql.VarChar(100), action)
                .input('AffectedTable', sql.VarChar(100), table)
                .input('AffectedRecordID', sql.Int, recordID)
                .input('LogMessage', sql.NVarChar(sql.MAX), message)
                .query(`
                    INSERT INTO Audit.AuditLogs (LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt)
                    VALUES (@LogSeverity, @UserID, @ActionPerformed, @AffectedTable, @AffectedRecordID, @LogMessage, GETDATE())
                `);
        } catch (err) {
            // Fallback console log if database logging fails
            console.error('System logger failed to write to AuditLogs table: ', err.message);
        }
    }

    static info(message, action = 'SYSTEM_EVENT', userID = null, table = 'None', recordID = null) {
        console.log(`[INFO] [${action}]: ${message}`);
        this.log('INFO', userID, action, table, recordID, message);
    }

    static warn(message, action = 'SYSTEM_WARNING', userID = null, table = 'None', recordID = null) {
        console.warn(`[WARN] [${action}]: ${message}`);
        this.log('WARN', userID, action, table, recordID, message);
    }

    static error(message, action = 'SYSTEM_ERROR', userID = null, table = 'None', recordID = null) {
        console.error(`[ERROR] [${action}]: ${message}`);
        this.log('ERROR', userID, action, table, recordID, message);
    }

    static fatal(message, action = 'SYSTEM_CRITICAL', userID = null, table = 'None', recordID = null) {
        console.error(`[FATAL] [${action}]: ${message}`);
        this.log('FATAL', userID, action, table, recordID, message);
    }
}

module.exports = Logger;
