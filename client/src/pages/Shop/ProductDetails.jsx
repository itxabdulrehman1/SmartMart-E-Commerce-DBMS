// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/pages/Shop/ProductDetails.jsx
// DESCRIPTION: ProductDetails page loading specific catalog item properties,
//              technical specification charts, and shopping cart submissions.
// ============================================================================

import React, { useState, useEffect, useContext } from 'react';
import { useParams, Link, useNavigate } from 'react-router-dom';
import { catalogAPI } from '../../services/api';
import { CartContext } from '../../context/CartContext';
import { AuthContext } from '../../context/AuthContext';
import SpecificationTable from '../../components/Product/SpecificationTable';
import { formatCurrency } from '../../utils/formatters';

const ProductDetails = () => {
    const { id } = useParams();
    const navigate = useNavigate();
    const { addToCart } = useContext(CartContext);
    const { isAuthenticated } = useContext(AuthContext);

    const [product, setProduct] = useState(null);
    const [quantity, setQuantity] = useState(1);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState('');
    const [actionMsg, setActionMsg] = useState('');
    const [adding, setAdding] = useState(false);

    useEffect(() => {
        fetchProduct();
    }, [id]);

    const fetchProduct = async () => {
        setLoading(true);
        setError('');
        try {
            const res = await catalogAPI.getProduct(id);
            setProduct(res.data.data);
        } catch (err) {
            setError('Product not found or database link severed.');
            console.error(err);
        } finally {
            setLoading(false);
        }
    };

    const handleQuantityChange = (val) => {
        const num = parseInt(val, 10);
        if (num > 0) setQuantity(num);
    };

    const handleAddToCart = async () => {
        if (!isAuthenticated) {
            setActionMsg('Please sign in to buy products.');
            setTimeout(() => navigate('/login'), 2000);
            return;
        }

        setAdding(true);
        setActionMsg('');
        try {
            await addToCart(product.ProductID, quantity);
            setActionMsg('Added successfully to your cart!');
            setTimeout(() => setActionMsg(''), 3000);
        } catch (err) {
            setActionMsg(err.message || 'Error updating cart inventory.');
        } finally {
            setAdding(false);
        }
    };

    if (loading) {
        return (
            <div class="container py-5 d-flex justify-content-center align-items-center min-vh-70">
                <div class="spinner-border text-primary" role="status"></div>
            </div>
        );
    }

    if (error || !product) {
        return (
            <div class="container py-5 text-center">
                <div class="card card-glass border-0 p-5">
                    <span class="fs-1 mb-3">⚠️</span>
                    <h3 class="fw-bold text-light">Item Not Found</h3>
                    <p class="text-secondary mb-4">{error || 'The requested product record could not be loaded.'}</p>
                    <Link to="/" class="btn btn-premium w-fit mx-auto">Return to Catalog</Link>
                </div>
            </div>
        );
    }

    const hasDiscount = product.DiscountPrice !== null && product.DiscountPrice > 0;
    const isLowStock = product.StockLevel <= product.ReorderPoint;

    return (
        <div class="container py-5 animate-fade-in">
            <Link to="/" class="btn btn-premium-outline btn-sm mb-4">← Back to Catalog</Link>
            
            <div class="row">
                <div class="col-lg-9 mx-auto">
                    <div class="card card-glass border-0 p-4 p-md-5">
                        <div class="d-flex align-items-center justify-content-between mb-3 border-bottom border-secondary border-opacity-10 pb-3">
                            <div>
                                <span class="badge badge-premium bg-secondary mb-2">{product.CategoryName || 'General Catalog'}</span>
                                <h1 class="fw-bold text-light text-gradient mb-1">{product.ProductName}</h1>
                                <p class="text-secondary fs-8 mb-0">SKU: <strong class="text-light">{product.SKU}</strong></p>
                            </div>
                            {hasDiscount && (
                                <span class="badge badge-premium bg-danger fs-7 py-2 px-3">
                                    ON SALE
                                </span>
                            )}
                        </div>

                        <div class="row my-4">
                            <div class="col-md-7 mb-4 mb-md-0">
                                <h5 class="text-light mb-3">Product Description</h5>
                                <p class="text-muted fs-6 mb-4">{product.Description || 'No description available for this item.'}</p>

                                <div class="d-flex align-items-center mb-3">
                                    <span class="text-light me-2 fs-7">Availability status:</span>
                                    {product.StockLevel > 0 ? (
                                        <span class={`badge ${isLowStock ? 'badge-low-stock' : 'badge-in-stock'}`}>
                                            {isLowStock ? `Low Stock (${product.StockLevel} left)` : `In Stock (${product.StockLevel} available)`}
                                        </span>
                                    ) : (
                                        <span class="badge bg-danger text-light py-1.5 px-2.5 fs-8">Out of Stock</span>
                                    )}
                                </div>
                            </div>

                            <div class="col-md-5">
                                <div class="card card-glass border-secondary border-opacity-15 p-4" style={{ background: 'rgba(0,0,0,0.1) !important' }}>
                                    <div class="mb-3 text-center text-md-start">
                                        <span class="text-secondary fs-8 d-block mb-1">Pricing Details</span>
                                        {hasDiscount ? (
                                            <>
                                                <span class="text-light fw-bold fs-3 me-2">{formatCurrency(product.DiscountPrice)}</span>
                                                <span class="text-secondary text-decoration-line-through fs-7">{formatCurrency(product.Price)}</span>
                                            </>
                                        ) : (
                                            <span class="text-light fw-bold fs-3">{formatCurrency(product.Price)}</span>
                                        )}
                                    </div>

                                    <label class="form-label text-secondary fs-8 fw-medium mb-1">Purchase Quantity</label>
                                    <div class="input-group mb-3">
                                        <button 
                                            onClick={() => handleQuantityChange(quantity - 1)}
                                            class="btn btn-outline-secondary border-secondary border-opacity-25 text-light px-3"
                                            disabled={quantity <= 1 || product.StockLevel <= 0}
                                        >-</button>
                                        <input 
                                            type="number" 
                                            class="form-control form-control-dark text-center border-start-0 border-end-0 py-1"
                                            value={quantity}
                                            onChange={(e) => handleQuantityChange(e.target.value)}
                                            disabled={product.StockLevel <= 0}
                                            style={{ maxWidth: '80px' }}
                                        />
                                        <button 
                                            onClick={() => handleQuantityChange(quantity + 1)}
                                            class="btn btn-outline-secondary border-secondary border-opacity-25 text-light px-3"
                                            disabled={quantity >= product.StockLevel || product.StockLevel <= 0}
                                        >+</button>
                                    </div>

                                    <button 
                                        onClick={handleAddToCart}
                                        disabled={adding || product.StockLevel <= 0}
                                        class="btn btn-premium w-100 py-2.5"
                                    >
                                        {adding ? 'Adding...' : product.StockLevel > 0 ? 'Add to Cart' : 'Out of Stock'}
                                    </button>

                                    {actionMsg && (
                                        <div class="alert alert-info border-0 rounded-3 text-center mt-3 mb-0 fs-8 py-2" role="alert">
                                            {actionMsg}
                                        </div>
                                    )}
                                </div>
                            </div>
                        </div>

                        {/* Technical Specifications Section */}
                        <SpecificationTable attributes={product.JSONAttributes} />
                    </div>
                </div>
            </div>
        </div>
    );
};

export default ProductDetails;
