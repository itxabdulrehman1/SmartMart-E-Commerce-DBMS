// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/components/Product/ProductCard.jsx
// DESCRIPTION: Reusable card layout displaying product details and add actions
// ============================================================================

import React, { useContext, useState } from 'react';
import { Link } from 'react-router-dom';
import { CartContext } from '../../context/CartContext';
import { AuthContext } from '../../context/AuthContext';
import { formatCurrency } from '../../utils/formatters';

const ProductCard = ({ product }) => {
    const { addToCart } = useContext(CartContext);
    const { isAuthenticated } = useContext(AuthContext);
    const [adding, setAdding] = useState(false);
    const [msg, setMsg] = useState('');

    const handleAddToCart = async (e) => {
        e.preventDefault(); // Prevent navigations when clicking inside details wrappers
        if (!isAuthenticated) {
            setMsg('Please sign in to add items.');
            return;
        }

        setAdding(true);
        setMsg('');
        try {
            await addToCart(product.ProductID, 1);
            setMsg('Added!');
            setTimeout(() => setMsg(''), 2000);
        } catch (err) {
            setMsg('Error adding item.');
        } finally {
            setAdding(false);
        }
    };

    const hasDiscount = product.DiscountPrice !== null && product.DiscountPrice > 0;

    return (
        <div class="col-md-4 col-sm-6 mb-4">
            <div class="card card-glass h-100 border-0 p-3">
                <Link to={`/product/${product.ProductID}`} class="text-decoration-none text-light flex-grow-1">
                    <div class="d-flex align-items-center justify-content-between mb-3">
                        <span class="text-secondary fs-8">SKU: {product.SKU}</span>
                        {hasDiscount && (
                            <span class="badge badge-premium bg-danger" style={{ fontSize: '0.7em', fontWeight: '600' }}>
                                ON SALE
                            </span>
                        )}
                    </div>
                    <h5 class="fw-bold mb-2 text-gradient text-truncate">{product.ProductName}</h5>
                    <p class="text-muted fs-7 line-clamp-2 mb-3">{product.Description || 'No description available.'}</p>
                </Link>

                <div class="d-flex align-items-center justify-content-between mt-auto pt-2 border-top border-secondary border-opacity-10">
                    <div>
                        {hasDiscount ? (
                            <>
                                <span class="text-light fw-bold fs-5 me-2">{formatCurrency(product.DiscountPrice)}</span>
                                <span class="text-secondary text-decoration-line-through fs-8">{formatCurrency(product.Price)}</span>
                            </>
                        ) : (
                            <span class="text-light fw-bold fs-5">{formatCurrency(product.Price)}</span>
                        )}
                    </div>
                    <button 
                        onClick={handleAddToCart} 
                        disabled={adding}
                        class="btn btn-premium btn-sm"
                    >
                        {adding ? 'Adding...' : msg || 'Add to Cart'}
                    </button>
                </div>
            </div>
        </div>
    );
};

export default ProductCard;
