// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/pages/Shop/Checkout.jsx
// DESCRIPTION: Checkout page validating final delivery locations and submitting orders
// ============================================================================

import React, { useState, useContext, useEffect } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import { CartContext } from '../../context/CartContext';
import { AuthContext } from '../../context/AuthContext';
import { orderAPI } from '../../services/api';
import { formatCurrency } from '../../utils/formatters';

const Checkout = () => {
    const { cartItems, cartTotal, clearCart } = useContext(CartContext);
    const { user } = useContext(AuthContext);
    const navigate = useNavigate();

    const [shippingAddress, setShippingAddress] = useState('');
    const [paymentMethod, setPaymentMethod] = useState('CreditCard');
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState('');
    const [success, setSuccess] = useState('');

    useEffect(() => {
        // Redirect if cart is empty
        if (cartItems.length === 0 && !success) {
            navigate('/cart');
        }
        
        // Auto-fill address from user context if available
        if (user && user.shippingAddress) {
            setShippingAddress(user.shippingAddress);
        }
    }, [cartItems, user, success, navigate]);

    // Financial estimations (for previewing totals)
    const shippingCost = cartTotal > 150 ? 0 : 15.00; // Free shipping over $150
    const taxAmount = cartTotal * 0.08; // 8% sales tax
    const totalAmount = cartTotal + shippingCost + taxAmount;

    const handleSubmit = async (e) => {
        e.preventDefault();
        setError('');
        setSuccess('');
        setLoading(true);

        try {
            const res = await orderAPI.checkout({ 
                shippingAddress,
                paymentMethod // Although backend primarily requires shippingAddress, sending method is good practice
            });
            
            setSuccess('Order placed successfully! Transaction completed.');
            clearCart();
            setTimeout(() => {
                navigate('/orders');
            }, 2500);
        } catch (err) {
            setError(err.response?.data?.message || 'Checkout failed. Check stock levels or database connectivity.');
            setLoading(false);
        }
    };

    return (
        <div class="container py-5 animate-fade-in">
            <h1 class="fw-bold text-light text-gradient mb-4">Secure Checkout</h1>

            {error && (
                <div class="alert alert-danger border-0 rounded-3 text-center mb-4" role="alert">
                    {error}
                </div>
            )}

            {success && (
                <div class="alert alert-success border-0 rounded-3 text-center mb-4" role="alert">
                    {success}
                </div>
            )}

            <div class="row">
                {/* Form details */}
                <div class="col-lg-7 mb-4">
                    <div class="card card-glass border-0 p-4">
                        <form onSubmit={handleSubmit}>
                            <h5 class="text-light mb-3 pb-2 border-bottom border-secondary border-opacity-10">1. Delivery Address</h5>
                            <div class="mb-4">
                                <label class="form-label text-secondary fs-8 fw-medium">Shipping Address</label>
                                <textarea 
                                    class="form-control form-control-dark" 
                                    placeholder="Enter full shipping address"
                                    rows="3"
                                    value={shippingAddress}
                                    onChange={(e) => setShippingAddress(e.target.value)}
                                    required 
                                />
                                <small class="text-muted fs-8">Ensure the address is accurate to prevent shipping disruptions.</small>
                            </div>

                            <h5 class="text-light mb-3 pb-2 border-bottom border-secondary border-opacity-10">2. Payment Method</h5>
                            <div class="mb-4">
                                <div class="card bg-transparent border border-secondary border-opacity-25 rounded-3 p-3 text-center"
                                     style={{ borderColor: 'rgba(240, 237, 229, 0.15)', background: 'rgba(240, 237, 229, 0.03)' }}>
                                    <span class="fs-3 mb-2 d-block">💵</span>
                                    <span class="text-light fw-bold fs-6 d-block mb-1">Cash on Delivery (COD)</span>
                                    <small class="text-muted fs-8">Pay with physical cash upon package delivery to your address.</small>
                                </div>
                            </div>

                            <button 
                                type="submit" 
                                disabled={loading || cartItems.length === 0}
                                class="btn btn-premium w-100 py-3 mt-3 fw-bold"
                            >
                                {loading ? 'Processing Order...' : `Place Order • ${formatCurrency(totalAmount)}`}
                            </button>
                        </form>
                    </div>
                </div>

                {/* Items Summary list */}
                <div class="col-lg-5">
                    <div class="card card-glass border-0 p-4">
                        <h5 class="text-light mb-3 pb-2 border-bottom border-secondary border-opacity-10">Items in Order</h5>
                        <div class="mb-4 overflow-auto" style={{ maxHeight: '200px' }}>
                            {cartItems.map(item => (
                                <div key={item.ProductID} class="d-flex justify-content-between align-items-center mb-3">
                                    <div class="flex-grow-1 text-truncate pe-2">
                                        <h6 class="text-light mb-0 text-truncate">{item.ProductName}</h6>
                                        <small class="text-secondary fs-8">Qty: {item.Quantity} × {formatCurrency(item.UnitPrice)}</small>
                                    </div>
                                    <span class="text-light fw-medium fs-7">{formatCurrency(item.LineTotal)}</span>
                                </div>
                            ))}
                        </div>

                        <h5 class="text-light mb-3 pb-2 border-bottom border-secondary border-opacity-10">Pricing Breakdown</h5>
                        <div class="d-flex justify-content-between mb-2 fs-7">
                            <span class="text-secondary">Cart Subtotal</span>
                            <span class="text-light">{formatCurrency(cartTotal)}</span>
                        </div>
                        <div class="d-flex justify-content-between mb-2 fs-7">
                            <span class="text-secondary">Shipping Cost</span>
                            <span class="text-light">
                                {shippingCost === 0 ? <strong class="text-success">FREE</strong> : formatCurrency(shippingCost)}
                            </span>
                        </div>
                        <div class="d-flex justify-content-between mb-3 fs-7">
                            <span class="text-secondary">Estimated Tax (8%)</span>
                            <span class="text-light">{formatCurrency(taxAmount)}</span>
                        </div>

                        <div class="d-flex justify-content-between border-top border-secondary border-opacity-10 pt-3 mb-2">
                            <h5 class="fw-bold text-light">Order Total</h5>
                            <h5 class="fw-bold text-gradient">{formatCurrency(totalAmount)}</h5>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    );
};

export default Checkout;
