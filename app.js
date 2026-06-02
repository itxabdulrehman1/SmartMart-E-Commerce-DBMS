// ============================================================================
// PROJECT: SmartMart Backend
// FILE: app.js
// DESCRIPTION: Express Application Initializer and Route Configuration
// ============================================================================

const express = require('express');
const cors = require('cors');

// Import Route modules
const authRoutes = require('./routes/auth.routes');
const catalogRoutes = require('./routes/catalog.routes');
const cartRoutes = require('./routes/cart.routes');
const orderRoutes = require('./routes/order.routes');
const analyticRoutes = require('./routes/analytic.routes');

// Import Global Error Catch-All Middleware
const errorHandler = require('./middlewares/error-handler');

const app = express();

// Register base middlewares
app.use(cors());
app.use(express.json());                     // Enables body-parser for json requests
app.use(express.urlencoded({ extended: true }));

// Map API endpoints
app.use('/api/auth', authRoutes);
app.use('/api', catalogRoutes); // Exposes /api/products, /api/categories
app.use('/api/cart', cartRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/analytics', analyticRoutes);

// Register catch-all error handling middleware at the end of stack
app.use(errorHandler);

module.exports = app;
