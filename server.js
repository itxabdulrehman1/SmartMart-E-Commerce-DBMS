// ============================================================================
// PROJECT: SmartMart Backend
// FILE: server.js
// DESCRIPTION: Entry point launching connection pool and listening on API port
// ============================================================================

// Load environment variables (e.g. from .env file in production)
require('dotenv').config({ silent: true });

const app = require('./app');
const { poolPromise } = require('./config/db');

const PORT = process.env.PORT || 5000;

// Resolve connection pool before listening on PORT
poolPromise
    .then(() => {
        app.listen(PORT, () => {
            console.log(`===================================================`);
            console.log(`  SmartMart Backend API Server running on port ${PORT} `);
            console.log(`  Active Environment: ${process.env.NODE_ENV || 'development'} `);
            console.log(`===================================================`);
        });
    })
    .catch(err => {
        console.error('Failed to start server due to database connection pool errors.');
        console.error(err);
        process.exit(1);
    });
