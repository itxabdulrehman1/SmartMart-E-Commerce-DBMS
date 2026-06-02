// ============================================================================
// PROJECT: SmartMart Backend
// FILE: routes/catalog.routes.js
// DESCRIPTION: Routing paths for Catalog browsing and admin catalog management
// ============================================================================

const express = require('express');
const router = express.Router();
const CatalogController = require('../controllers/catalog.controller');
const authenticate = require('../middlewares/authenticate');
const authorize = require('../middlewares/authorize');
const Validator = require('../middlewares/validator');

// Public catalog routes
router.get('/products', CatalogController.getProducts);
router.get('/products/:id', CatalogController.getProductDetails);
router.get('/categories', CatalogController.getCategories);

// Secured administrative routes
router.post(
    '/products', 
    authenticate, 
    authorize(['Manager', 'Seller', 'DBA']), 
    Validator.validateProduct, 
    CatalogController.addProduct
);

router.post(
    '/products/:id/stock', 
    authenticate, 
    authorize(['Manager', 'DBA']), 
    CatalogController.updateStock
);

module.exports = router;
