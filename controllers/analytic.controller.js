// ============================================================================
// PROJECT: SmartMart Backend
// FILE: controllers/analytic.controller.js
// DESCRIPTION: Controller serving multi-dimensional dashboard metrics
// ============================================================================

const AnalyticService = require('../services/analytic.service');

class AnalyticController {
    /**
     * GET /api/analytics/dashboard
     */
    static async getDashboardData(req, res, next) {
        try {
            const metrics = await AnalyticService.getDashboardMetrics();
            res.status(200).json({
                success: true,
                data: metrics
            });
        } catch (err) {
            next(err);
        }
    }
}

module.exports = AnalyticController;
