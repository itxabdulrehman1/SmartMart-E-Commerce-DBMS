// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/pages/Shop/Cart.jsx
// DESCRIPTION: Cart details page aggregating selected items, quantity updates,
//              and checkout navigations.
// ============================================================================

import React, { useContext } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { CartContext } from '../../context/CartContext';
import { formatCurrency } from '../../utils/formatters';

const Cart = () => {
    const { cartItems, cartTotal, loading, updateQuantity, removeFromCart } = useContext(CartContext);
    const navigate = useNavigate();

    const handleQuantityChange = async (productID, currentQty, amount) => {
        try {
            await updateQuantity(productID, currentQty + amount);
        } catch (err) {
            alert(err.message || 'Failed to update item quantity.');
        }
    };

    const handleRemoveItem = async (productID) => {
        try {
            await removeFromCart(productID);
        } catch (err) {
            alert(err.message || 'Failed to remove item.');
        }
    };

    if (loading) {
        return (
            <div class="container py-5 d-flex justify-content-center align-items-center min-vh-70">
                <div class="spinner-border text-primary" role="status"></div>
            </div>
        );
    }

    return (
        <div class="container py-5 animate-fade-in">
            <h1 class="fw-bold text-light text-gradient mb-4">Your Shopping Cart</h1>

            {cartItems.length === 0 ? (
                <div class="card card-glass border-0 text-center p-5">
                    <span class="fs-1 mb-3">🛒</span>
                    <h3 class="fw-bold text-light">Your Cart is Empty</h3>
                    <p class="text-secondary mb-4">You have not added any product items to your cart yet.</p>
                    <Link to="/" class="btn btn-premium w-fit mx-auto">Start Shopping</Link>
                </div>
            ) : (
                <div class="row">
                    {/* Cart Items List */}
                    <div class="col-lg-8 mb-4">
                        <div class="card card-glass border-0 p-4">
                            <div class="d-none d-md-flex row fw-bold text-secondary fs-8 border-bottom border-secondary border-opacity-10 pb-2 mb-3">
                                <div class="col-md-6">Product Details</div>
                                <div class="col-md-2 text-center">Unit Price</div>
                                <div class="col-md-2 text-center">Quantity</div>
                                <div class="col-md-2 text-end">Total Price</div>
                            </div>

                            {cartItems.map(item => (
                                <div key={item.ProductID} class="cart-row row align-items-center">
                                    {/* Column 1: Info */}
                                    <div class="col-md-6 mb-3 mb-md-0">
                                        <div class="d-flex align-items-center">
                                            <span class="fs-3 me-3">📦</span>
                                            <div>
                                                <h5 class="fw-bold mb-1 text-light">
                                                    <Link to={`/product/${item.ProductID}`} class="text-decoration-none text-light hover-primary">
                                                        {item.ProductName}
                                                    </Link>
                                                </h5>
                                                <span class="text-secondary fs-8">SKU: {item.SKU}</span>
                                            </div>
                                        </div>
                                    </div>

                                    {/* Column 2: Price */}
                                    <div class="col-md-2 col-4 text-start text-md-center">
                                        <span class="text-secondary d-md-none fs-8 d-block">Unit Price</span>
                                        <span class="text-light">{formatCurrency(item.UnitPrice)}</span>
                                    </div>

                                    {/* Column 3: Quantity Control */}
                                    <div class="col-md-2 col-4 text-start text-md-center">
                                        <span class="text-secondary d-md-none fs-8 d-block">Quantity</span>
                                        <div class="d-flex justify-content-center align-items-center">
                                            <button 
                                                onClick={() => handleQuantityChange(item.ProductID, item.Quantity, -1)}
                                                class="btn btn-sm btn-outline-secondary text-light px-2 py-0"
                                            >-</button>
                                            <span class="text-light mx-2 fs-7 fw-medium">{item.Quantity}</span>
                                            <button 
                                                onClick={() => handleQuantityChange(item.ProductID, item.Quantity, 1)}
                                                class="btn btn-sm btn-outline-secondary text-light px-2 py-0"
                                                disabled={item.Quantity >= item.StockLevel}
                                            >+</button>
                                        </div>
                                    </div>

                                    {/* Column 4: Total & Delete */}
                                    <div class="col-md-2 col-4 text-end">
                                        <span class="text-secondary d-md-none fs-8 d-block">Line Total</span>
                                        <span class="text-gradient fw-bold d-block mb-1">{formatCurrency(item.LineTotal)}</span>
                                        <button 
                                            onClick={() => handleRemoveItem(item.ProductID)}
                                            class="btn btn-link text-danger fs-8 p-0 text-decoration-none"
                                        >
                                            Remove Item
                                        </button>
                                    </div>
                                </div>
                            ))}
                        </div>
                    </div>

                    {/* Summary Sidebar Panel */}
                    <div class="col-lg-4">
                        <div class="card card-glass border-0 p-4">
                            <h4 class="fw-bold text-light mb-3 pb-2 border-bottom border-secondary border-opacity-10">Order Summary</h4>
                            
                            <div class="d-flex justify-content-between mb-2">
                                <span class="text-secondary">Subtotal</span>
                                <span class="text-light">{formatCurrency(cartTotal)}</span>
                            </div>
                            <div class="d-flex justify-content-between mb-2">
                                <span class="text-secondary">Shipping Cost</span>
                                <span class="text-success fs-8">Calculated at Checkout</span>
                            </div>
                            <div class="d-flex justify-content-between mb-4">
                                <span class="text-secondary">Tax Rate</span>
                                <span class="text-success fs-8">Calculated at Checkout</span>
                            </div>

                            <div class="d-flex justify-content-between mb-4 border-top border-secondary border-opacity-10 pt-3">
                                <h5 class="fw-bold text-light">Estimated Total</h5>
                                <h5 class="fw-bold text-gradient">{formatCurrency(cartTotal)}</h5>
                            </div>

                            <button 
                                onClick={() => navigate('/checkout')}
                                class="btn btn-premium w-100 py-2.5 mb-2"
                            >
                                Proceed to Checkout
                            </button>
                            <Link 
                                to="/" 
                                class="btn btn-premium-outline w-100 py-2 text-center text-decoration-none"
                            >
                                Continue Shopping
                            </Link>
                        </div>
                    </div>
                </div>
            )}
        </div>
    );
};

export default Cart;
