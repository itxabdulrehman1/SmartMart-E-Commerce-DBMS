// ============================================================================
// PROJECT: SmartMart Backend
// FILE: services/catalog.service.js
// DESCRIPTION: Service layer coordinating catalog listings and inventory changes
// ============================================================================

const ProductRepository = require('../repositories/product.repository');
const Logger = require('../utils/logger');

class CatalogService {
    /**
     * Parses the string JSONAttributes column of a product safely.
     * @param {object} product - Raw DB product record
     * @returns {object} - Product with parsed attributes
     */
    static parseAttributes(product) {
        if (!product) return null;
        try {
            return {
                ...product,
                attributes: product.JSONAttributes ? JSON.parse(product.JSONAttributes) : null
            };
        } catch (err) {
            // Keep original column if string parser fails
            return {
                ...product,
                attributes: null
            };
        }
    }

    /**
     * Retrieves all categories.
     * @returns {Promise<object[]>}
     */
    static async getCategories() {
        return await ProductRepository.getAllCategories();
    }

    /**
     * Lists active catalog products, parsing JSON columns before sending them.
     * @param {number|null} categoryID
     * @returns {Promise<object[]>}
     */
    static async getProducts(categoryID = null) {
        const products = await ProductRepository.getActiveProducts(categoryID);
        return products.map(p => this.parseAttributes(p));
    }

    /**
     * Gets product details by ID.
     * @param {number} productID
     * @returns {Promise<object>}
     */
    static async getProductDetails(productID) {
        const product = await ProductRepository.getProductById(productID);
        if (!product) {
            throw new Error('Product not found or discontinued.');
        }
        return this.parseAttributes(product);
    }

    /**
     * Creates a new product catalog listing.
     * @param {object} product - Details mapping category, name, SKU, price, attributes, shelf location
     * @returns {Promise<number>} - New ProductID
     */
    static async createProduct(product) {
        const newProductID = await ProductRepository.addProduct(product);
        Logger.info(`Product created by administrator. ID: ${newProductID}`, 'CATALOG_PRODUCT_CREATED', null, 'Catalog.Products', newProductID);
        return newProductID;
    }

    /**
     * Updates warehouse stock quantity.
     * @param {number} productID
     * @param {number} quantityChange
     * @param {string} reason
     * @returns {Promise<void>}
     */
    static async adjustStock(productID, quantityChange, reason) {
        await ProductRepository.updateStock(productID, quantityChange, reason);
        Logger.info(`Stock adjusted for ProductID ${productID} by quantity ${quantityChange}`, 'CATALOG_STOCK_ADJUSTED', null, 'Catalog.Inventory', productID);
    }
}

module.exports = CatalogService;
