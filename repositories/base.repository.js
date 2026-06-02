// ============================================================================
// PROJECT: SmartMart Backend
// FILE: repositories/base.repository.js
// DESCRIPTION: Base class with standard SQL Server query execution wrappers
// ============================================================================

const { poolPromise, sql } = require('../config/db');
const DatabaseError = require('../utils/database-error');

class BaseRepository {
    /**
     * Executes a raw SQL query.
     * @param {string} queryStr - T-SQL query string
     * @param {object} inputs - Object mapping parameter keys to { type, value }
     * @returns {Promise<object>} - Result recordset
     */
    static async executeQuery(queryStr, inputs = {}) {
        try {
            const pool = await poolPromise;
            const request = pool.request();

            // Bind parameterized inputs safely to prevent SQL injection
            Object.keys(inputs).forEach(key => {
                const { type, value } = inputs[key];
                request.input(key, type, value);
            });

            const result = await request.query(queryStr);
            return result;
        } catch (err) {
            throw DatabaseError.parse(err);
        }
    }
}

module.exports = {
    BaseRepository,
    sql
};
