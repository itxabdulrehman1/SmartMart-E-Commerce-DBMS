// ============================================================================
// PROJECT: SmartMart Backend
// FILE: controllers/catalog.controller.js
// DESCRIPTION: Controller serving product search, categories, and stock updates
// ============================================================================

const CatalogService = require('../services/catalog.service');

class CatalogController {
    /**
     * GET /api/products
     */
    static async getProducts(req, res, next) {
        try {
            const categoryID = req.query.categoryID ? parseInt(req.query.categoryID, 10) : null;
            const products = await CatalogService.getProducts(categoryID);
            res.status(200).json({ success: true, data: products });
        } catch (err) {
            next(err);
        }
    }

    /**
     * GET /api/products/:id
     */
    static async getProductDetails(req, res, next) {
        try {
            const productID = parseInt(req.params.id, 10);
            const product = await CatalogService.getProductDetails(productID);
            res.status(200).json({ success: true, data: product });
        } catch (err) {
            next(err);
        }
    }

    /**
     * GET /api/categories
     */
    static async getCategories(req, res, next) {
        try {
            const categories = await CatalogService.getCategories();
            res.status(200).json({ success: true, data: categories });
        } catch (err) {
            next(err);
        }
    }

    /**
     * POST /api/products (Admin/Sellers only)
     */
    static async addProduct(req, res, next) {
        try {
            const { categoryID, productName, sku, price, discountPrice, description, jsonAttributes, warehouseLocation } = req.body;
            
            const newProductID = await CatalogService.createProduct({
                categoryID, productName, sku, price, discountPrice, description, jsonAttributes, warehouseLocation
            });

            res.status(211).json({
                success: true,
                message: 'Product created and inventory initialized successfully.',
                data: { productID: newProductID }
            });
        } catch (err) {
            next(err);
        }
    }

    /**
     * POST /api/products/:id/stock (Admin/Managers only)
     */
    static async updateStock(req, res, next) {
        try {
            const productID = parseInt(req.params.id, 10);
            const { quantityChange, reason } = req.body;

            await CatalogService.adjustStock(productID, quantityChange, reason);
            res.status(200).json({
                success: true,
                message: 'Inventory stock level adjusted successfully.'
            });
        } catch (err) {
            next(err);
        }
    }
}

module.exports = CatalogController;
