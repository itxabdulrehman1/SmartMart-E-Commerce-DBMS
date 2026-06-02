// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/pages/Admin/AdminDashboard.jsx
// DESCRIPTION: Admin Dashboard providing product additions and stock level updates
// ============================================================================

import React, { useState, useEffect } from 'react';
import { catalogAPI } from '../../services/api';
import Sidebar from '../../components/Common/Sidebar';

const AdminDashboard = () => {
    // Navigation panels: 'products' | 'add' | 'stock'
    const [activeTab, setActiveTab] = useState('products');

    const [products, setProducts] = useState([]);
    const [categories, setCategories] = useState([]);
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState('');
    const [success, setSuccess] = useState('');

    // Form inputs for Add Product
    const [productName, setProductName] = useState('');
    const [sku, setSku] = useState('');
    const [price, setPrice] = useState('');
    const [discountPrice, setDiscountPrice] = useState('');
    const [description, setDescription] = useState('');
    const [categoryID, setCategoryID] = useState('');
    const [warehouseLocation, setWarehouseLocation] = useState('');
    const [jsonAttributes, setJsonAttributes] = useState('{\n  "brand": "",\n  "color": "",\n  "warranty": ""\n}');

    // Form inputs for Adjust Stock
    const [selectedProductID, setSelectedProductID] = useState('');
    const [quantityChange, setQuantityChange] = useState('');
    const [adjustmentReason, setAdjustmentReason] = useState('Stock Refill');

    useEffect(() => {
        fetchData();
    }, []);

    const fetchData = async () => {
        setLoading(true);
        setError('');
        try {
            const prodRes = await catalogAPI.getProducts();
            const catRes = await catalogAPI.getCategories();
            setProducts(prodRes.data.data);
            setCategories(catRes.data.data);
            if (catRes.data.data.length > 0 && !categoryID) {
                setCategoryID(catRes.data.data[0].CategoryID);
            }
        } catch (err) {
            setError('Failed to fetch administrator console listings.');
            console.error(err);
        } finally {
            setLoading(false);
        }
    };

    const handleAddProductSubmit = async (e) => {
        e.preventDefault();
        setError('');
        setSuccess('');

        // Basic JSON validation before submitting
        let parsedJSON = null;
        if (jsonAttributes.trim()) {
            try {
                parsedJSON = JSON.parse(jsonAttributes);
            } catch (e) {
                setError('Invalid JSON attributes formatting. Must be a valid JSON object.');
                return;
            }
        }

        const payload = {
            categoryID: parseInt(categoryID, 10),
            productName,
            sku,
            price: parseFloat(price),
            discountPrice: discountPrice ? parseFloat(discountPrice) : null,
            description,
            jsonAttributes: parsedJSON ? JSON.stringify(parsedJSON) : null,
            warehouseLocation
        };

        try {
            await catalogAPI.addProduct(payload);
            setSuccess('Product successfully added and inventory initialized!');
            // Reset fields
            setProductName('');
            setSku('');
            setPrice('');
            setDiscountPrice('');
            setDescription('');
            setWarehouseLocation('');
            setJsonAttributes('{\n  "brand": "",\n  "color": "",\n  "warranty": ""\n}');
            fetchData();
        } catch (err) {
            setError(err.response?.data?.message || 'Failed to add product.');
        }
    };

    const handleAdjustStockSubmit = async (e) => {
        e.preventDefault();
        setError('');
        setSuccess('');

        const payload = {
            quantityChange: parseInt(quantityChange, 10),
            reason: adjustmentReason
        };

        try {
            await catalogAPI.updateStock(selectedProductID, payload);
            setSuccess('Inventory stock adjusted successfully.');
            setQuantityChange('');
            setSelectedProductID('');
            fetchData();
        } catch (err) {
            setError(err.response?.data?.message || 'Failed to adjust inventory level.');
        }
    };

    // Derived lists: products with low stock level warnings
    const lowStockProducts = products.filter(p => p.StockLevel <= p.ReorderPoint);

    return (
        <div class="d-flex">
            {/* Admin navigation drawer */}
            <Sidebar />

            <div class="flex-grow-1 p-4 p-md-5 animate-fade-in" style={{ minHeight: 'calc(100vh - 56px)' }}>
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <div>
                        <h1 class="fw-bold text-light text-gradient mb-1">Operations Control</h1>
                        <p class="text-secondary fs-7 mb-0">System stock and inventory parameters panel</p>
                    </div>

                    <div class="btn-group">
                        <button 
                            onClick={() => { setActiveTab('products'); setError(''); setSuccess(''); }}
                            class={`btn btn-sm ${activeTab === 'products' ? 'btn-premium' : 'btn-premium-outline'}`}
                        >
                            Products Log
                        </button>
                        <button 
                            onClick={() => { setActiveTab('add'); setError(''); setSuccess(''); }}
                            class={`btn btn-sm ${activeTab === 'add' ? 'btn-premium' : 'btn-premium-outline'}`}
                        >
                            Add Product
                        </button>
                        <button 
                            onClick={() => { setActiveTab('stock'); setError(''); setSuccess(''); }}
                            class={`btn btn-sm ${activeTab === 'stock' ? 'btn-premium' : 'btn-premium-outline'}`}
                        >
                            Adjust Inventory
                        </button>
                    </div>
                </div>

                {error && (
                    <div class="alert alert-danger border-0 rounded-3 text-center mb-4 fs-7" role="alert">
                        {error}
                    </div>
                )}

                {success && (
                    <div class="alert alert-success border-0 rounded-3 text-center mb-4 fs-7" role="alert">
                        {success}
                    </div>
                )}

                {/* Sub-Panel: Products Log */}
                {activeTab === 'products' && (
                    <div>
                        {/* Summary Metrics */}
                        <div class="row mb-4">
                            <div class="col-md-6 mb-3 mb-md-0">
                                <div class="card card-glass border-0 p-3 text-center">
                                    <h6 class="text-secondary fs-8 uppercase mb-1">Total Products</h6>
                                    <h3 class="fw-bold text-light">{products.length}</h3>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="card card-glass border-0 p-3 text-center" style={{ borderColor: 'rgba(250, 160, 40, 0.2) !important' }}>
                                    <h6 class="text-warning fs-8 uppercase mb-1">Low Stock Warnings</h6>
                                    <h3 class="fw-bold text-warning">{lowStockProducts.length}</h3>
                                </div>
                            </div>
                        </div>

                        {/* List */}
                        <div class="card card-glass border-0 p-4">
                            <h5 class="fw-bold text-light mb-3">Inventory Registry</h5>
                            {loading ? (
                                <div class="text-center py-4">
                                    <div class="spinner-border text-primary" role="status"></div>
                                </div>
                            ) : products.length === 0 ? (
                                <p class="text-secondary text-center mb-0 fs-7">No items currently stored in the database catalog.</p>
                            ) : (
                                <div class="table-responsive">
                                    <table class="table table-dark-custom mb-0 fs-7">
                                        <thead>
                                            <tr>
                                                <th>SKU</th>
                                                <th>Product Name</th>
                                                <th>Category</th>
                                                <th>Warehouse Location</th>
                                                <th class="text-end">Stock Level</th>
                                                <th class="text-end">Reorder Pt</th>
                                                <th>Status</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            {products.map(p => {
                                                const isLow = p.StockLevel <= p.ReorderPoint;
                                                return (
                                                    <tr key={p.ProductID}>
                                                        <td class="text-secondary fw-medium">{p.SKU}</td>
                                                        <td class="text-light fw-bold">{p.ProductName}</td>
                                                        <td class="text-secondary">{p.CategoryName}</td>
                                                        <td class="text-secondary">{p.WarehouseLocation || 'Main WH'}</td>
                                                        <td class="text-end text-light fw-bold">{p.StockLevel}</td>
                                                        <td class="text-end text-secondary">{p.ReorderPoint}</td>
                                                        <td>
                                                            {p.StockLevel <= 0 ? (
                                                                <span class="badge bg-danger text-light fs-9">Out of Stock</span>
                                                            ) : isLow ? (
                                                                <span class="badge badge-low-stock fs-9">Low Stock</span>
                                                            ) : (
                                                                <span class="badge badge-in-stock fs-9">In Stock</span>
                                                            )}
                                                        </td>
                                                    </tr>
                                                );
                                            })}
                                        </tbody>
                                    </table>
                                </div>
                            )}
                        </div>
                    </div>
                )}

                {/* Sub-Panel: Add Product */}
                {activeTab === 'add' && (
                    <div class="card card-glass border-0 p-4">
                        <h5 class="fw-bold text-light mb-4 pb-2 border-bottom border-secondary border-opacity-10">Add New Product Details</h5>
                        <form onSubmit={handleAddProductSubmit}>
                            <div class="row mb-3">
                                <div class="col-md-6 mb-3 mb-md-0">
                                    <label class="form-label text-light fs-8">Product Name</label>
                                    <input 
                                        type="text" 
                                        class="form-control form-control-dark" 
                                        placeholder="e.g. Ultra Smartwatch"
                                        value={productName}
                                        onChange={(e) => setProductName(e.target.value)}
                                        required 
                                    />
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label text-light fs-8">SKU Code</label>
                                    <input 
                                        type="text" 
                                        class="form-control form-control-dark" 
                                        placeholder="e.g. TECH-SMWATCH-01"
                                        value={sku}
                                        onChange={(e) => setSku(e.target.value)}
                                        required 
                                    />
                                </div>
                            </div>

                            <div class="row mb-3">
                                <div class="col-md-6 mb-3 mb-md-0">
                                    <label class="form-label text-light fs-8">Base Price ($)</label>
                                    <input 
                                        type="number" 
                                        step="0.01"
                                        class="form-control form-control-dark" 
                                        placeholder="199.99"
                                        value={price}
                                        onChange={(e) => setPrice(e.target.value)}
                                        required 
                                    />
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label text-light fs-8">Discount Price ($ - Optional)</label>
                                    <input 
                                        type="number" 
                                        step="0.01"
                                        class="form-control form-control-dark" 
                                        placeholder="149.99"
                                        value={discountPrice}
                                        onChange={(e) => setDiscountPrice(e.target.value)}
                                    />
                                </div>
                            </div>

                            <div class="row mb-3">
                                <div class="col-md-6 mb-3 mb-md-0">
                                    <label class="form-label text-light fs-8">Category</label>
                                    <select 
                                        class="form-select form-control-dark"
                                        value={categoryID}
                                        onChange={(e) => setCategoryID(e.target.value)}
                                        required
                                    >
                                        {categories.map(cat => (
                                            <option key={cat.CategoryID} value={cat.CategoryID}>
                                                {cat.CategoryName}
                                            </option>
                                        ))}
                                    </select>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label text-light fs-8">Warehouse Location / Aisle</label>
                                    <input 
                                        type="text" 
                                        class="form-control form-control-dark" 
                                        placeholder="e.g. Aisle-B4"
                                        value={warehouseLocation}
                                        onChange={(e) => setWarehouseLocation(e.target.value)}
                                        required 
                                    />
                                </div>
                            </div>

                            <div class="mb-3">
                                <label class="form-label text-light fs-8">Description</label>
                                <textarea 
                                    class="form-control form-control-dark" 
                                    placeholder="Enter product specification description..."
                                    rows="2"
                                    value={description}
                                    onChange={(e) => setDescription(e.target.value)}
                                />
                            </div>

                            <div class="mb-4">
                                <label class="form-label text-light fs-8">Specification Attributes (JSON format)</label>
                                <textarea 
                                    class="form-control form-control-dark font-monospace text-light fs-8" 
                                    rows="5"
                                    value={jsonAttributes}
                                    onChange={(e) => setJsonAttributes(e.target.value)}
                                    style={{ lineHeight: '1.4' }}
                                />
                                <small class="text-muted fs-8">Key-value entries representing specific hardware specifications.</small>
                            </div>

                            <button type="submit" class="btn btn-premium py-2 px-5">Create Product</button>
                        </form>
                    </div>
                )}

                {/* Sub-Panel: Adjust Inventory */}
                {activeTab === 'stock' && (
                    <div class="card card-glass border-0 p-4">
                        <h5 class="fw-bold text-light mb-4 pb-2 border-bottom border-secondary border-opacity-10">Adjust Warehouse Stock Levels</h5>
                        <form onSubmit={handleAdjustStockSubmit}>
                            <div class="mb-3">
                                <label class="form-label text-light fs-8">Select Product</label>
                                <select 
                                    class="form-select form-control-dark"
                                    value={selectedProductID}
                                    onChange={(e) => setSelectedProductID(e.target.value)}
                                    required
                                >
                                    <option value="">-- Choose Product Item --</option>
                                    {products.map(p => (
                                        <option key={p.ProductID} value={p.ProductID}>
                                            {p.ProductName} ({p.SKU}) - Current Stock: {p.StockLevel}
                                        </option>
                                    ))}
                                </select>
                            </div>

                            <div class="mb-3">
                                <label class="form-label text-light fs-8">Quantity Adjustment</label>
                                <input 
                                    type="number" 
                                    class="form-control form-control-dark" 
                                    placeholder="Use positive numbers to add, negative numbers to deduct"
                                    value={quantityChange}
                                    onChange={(e) => setQuantityChange(e.target.value)}
                                    required 
                                />
                                <small class="text-muted fs-8">Example: `50` refills inventory, `-10` logs damaged item removal.</small>
                            </div>

                            <div class="mb-4">
                                <label class="form-label text-light fs-8">Adjustment Reason</label>
                                <select 
                                    class="form-select form-control-dark"
                                    value={adjustmentReason}
                                    onChange={(e) => setAdjustmentReason(e.target.value)}
                                    required
                                >
                                    <option value="Stock Refill">Stock Refill</option>
                                    <option value="Manual Discrepancy Adjustment">Manual Discrepancy Adjustment</option>
                                    <option value="Damaged Inventory Removal">Damaged Inventory Removal</option>
                                    <option value="Audited Update">Audited Update</option>
                                </select>
                            </div>

                            <button type="submit" class="btn btn-premium py-2 px-5" disabled={!selectedProductID}>
                                Adjust Stock Level
                            </button>
                        </form>
                    </div>
                )}
            </div>
        </div>
    );
};

export default AdminDashboard;
// ============================================================================
