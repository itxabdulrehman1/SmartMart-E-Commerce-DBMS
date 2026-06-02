// ============================================================================
// PROJECT: SmartMart Backend
// FILE: config/db.js
// DESCRIPTION: SQL Server Connection Pool Configuration using the mssql driver
// ============================================================================

const sql = require('mssql');

const dbConfig = {
    user: process.env.DB_USER || 'sa',
    password: process.env.DB_PASSWORD || 'StrongPassword123',
    server: process.env.DB_SERVER || 'localhost',
    database: process.env.DB_DATABASE || 'smartmart_oltp',
    port: parseInt(process.env.DB_PORT, 10) || 1433,
    options: {
        encrypt: process.env.DB_ENCRYPT === 'true', // Set to true if using cloud database
        trustServerCertificate: true,             // Crucial for development / self-signed SSL certs
        enableArithAbort: true
    },
    pool: {
        max: 10,                                  // Maximum number of active connections in the pool
        min: 0,                                   // Minimum number of active connections
        idleTimeoutMillis: 30000                  // How long a connection can remain idle before closing
    }
};

// Instantiate the ConnectionPool and handle promise outcomes
const poolPromise = new sql.ConnectionPool(dbConfig)
    .connect()
    .then(pool => {
        console.log('Successfully established connection pool to SQL Server 2014.');
        return pool;
    })
    .catch(err => {
        console.error('Database connection failed! Exception details: ', err);
        process.exit(1);                          // Shutdown application if connection cannot be established
    });

module.exports = {
    sql,
    poolPromise
};
