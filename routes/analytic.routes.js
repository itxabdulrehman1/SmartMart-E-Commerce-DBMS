// ============================================================================
// PROJECT: SmartMart Backend
// FILE: routes/analytic.routes.js
// DESCRIPTION: Routing paths for administrative multi-dimensional reports
// ============================================================================

const express = require('express');
const router = express.Router();
const AnalyticController = require('../controllers/analytic.controller');
const authenticate = require('../middlewares/authenticate');
const authorize = require('../middlewares/authorize');

// Restrict analytics route to DBA and Manager roles
router.get(
    '/dashboard', 
    authenticate, 
    authorize(['Manager', 'DBA']), 
    AnalyticController.getDashboardData
);

module.exports = router;
