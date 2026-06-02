// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/pages/Shop/Products.jsx
// DESCRIPTION: Products browser catalog listing items by category filters and query
// ============================================================================

import React, { useState, useEffect } from 'react';
import { catalogAPI } from '../../services/api';
import ProductCard from '../../components/Product/ProductCard';

const Products = () => {
    const [products, setProducts] = useState([]);
    const [categories, setCategories] = useState([]);
    const [selectedCategory, setSelectedCategory] = useState(null);
    const [searchQuery, setSearchQuery] = useState('');
    
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState('');

    useEffect(() => {
        fetchCategories();
    }, []);

    useEffect(() => {
        fetchProducts();
    }, [selectedCategory]);

    const fetchCategories = async () => {
        try {
            const res = await catalogAPI.getCategories();
            setCategories(res.data.data);
        } catch (err) {
            console.error('Failed to load categories:', err);
        }
    };

    const fetchProducts = async () => {
        setLoading(true);
        setError('');
        try {
            const res = await catalogAPI.getProducts(selectedCategory);
            setProducts(res.data.data);
        } catch (err) {
            setError('Failed to load products. Check server logs.');
            console.error(err);
        } finally {
            setLoading(false);
        }
    };

    // Filter products locally by name or SKU search queries
    const filteredProducts = products.filter(product => {
        const query = searchQuery.toLowerCase();
        return (
            product.ProductName.toLowerCase().includes(query) ||
            product.SKU.toLowerCase().includes(query) ||
            (product.Description && product.Description.toLowerCase().includes(query))
        );
    });

    return (
        <div class="container py-4 animate-fade-in">
            {/* Header Banner */}
            <div class="card card-glass border-0 p-4 p-md-5 mb-4 text-center text-md-start">
                <div class="row align-items-center">
                    <div class="col-md-8">
                        <h1 class="fw-bold text-gradient mb-2">Explore SmartMart Catalog</h1>
                        <p class="text-secondary mb-0">High quality products backed by fully transactional ADBMS operations.</p>
                    </div>
                    <div class="col-md-4 mt-3 mt-md-0">
                        <input 
                            type="text" 
                            class="form-control form-control-dark" 
                            placeholder="Search by Name or SKU..."
                            value={searchQuery}
                            onChange={(e) => setSearchQuery(e.target.value)}
                        />
                    </div>
                </div>
            </div>

            <div class="row">
                {/* Category Sidebar Filter */}
                <div class="col-md-3 mb-4">
                    <div class="card card-glass border-0 p-3">
                        <h5 class="fw-bold text-light mb-3 pb-2 border-bottom border-secondary border-opacity-10">Categories</h5>
                        <div class="list-group list-group-flush bg-transparent">
                            <button
                                onClick={() => setSelectedCategory(null)}
                                class={`list-group-item list-group-item-action border-0 px-2 py-2.5 rounded-3 mb-1 text-light bg-transparent ${
                                    selectedCategory === null ? 'active fw-bold text-gradient' : ''
                                }`}
                                style={selectedCategory === null ? { background: 'rgba(255,255,255,0.02) !important' } : {}}
                            >
                                🌐 All Categories
                            </button>
                            {categories.map(cat => (
                                <button
                                    key={cat.CategoryID}
                                    onClick={() => setSelectedCategory(cat.CategoryID)}
                                    class={`list-group-item list-group-item-action border-0 px-2 py-2.5 rounded-3 mb-1 text-light bg-transparent ${
                                        selectedCategory === cat.CategoryID ? 'active fw-bold text-gradient' : ''
                                    }`}
                                >
                                    📁 {cat.CategoryName}
                                </button>
                            ))}
                        </div>
                    </div>
                </div>

                {/* Products Grid */}
                <div class="col-md-9">
                    {error && (
                        <div class="alert alert-danger border-0 rounded-3 text-center" role="alert">
                            {error}
                        </div>
                    )}

                    {loading ? (
                        <div class="d-flex justify-content-center align-items-center py-5">
                            <div class="spinner-border text-primary" role="status"></div>
                        </div>
                    ) : filteredProducts.length === 0 ? (
                        <div class="card card-glass border-0 text-center p-5">
                            <span class="fs-1 mb-3">🔍</span>
                            <h4 class="fw-bold text-light">No Products Found</h4>
                            <p class="text-secondary mb-0">Try adjusting your filters or search keywords.</p>
                        </div>
                    ) : (
                        <div class="row">
                            {filteredProducts.map(product => (
                                <ProductCard key={product.ProductID} product={product} />
                            ))}
                        </div>
                    )}
                </div>
            </div>
        </div>
    );
};

export default Products;
