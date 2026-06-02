// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/context/CartContext.jsx
// DESCRIPTION: CartContext provider coordinating shopping cart items and totals
// ============================================================================

import React, { createContext, useState, useEffect, useContext } from 'react';
import { cartAPI } from '../services/api';
import { AuthContext } from './AuthContext';

export const CartContext = createContext();

export const CartProvider = ({ children }) => {
    const { isAuthenticated, user } = useContext(AuthContext);
    const [cartItems, setCartItems] = useState([]);
    const [loading, setLoading] = useState(false);

    // Load customer cart details upon successful login
    useEffect(() => {
        if (isAuthenticated && user?.customerID) {
            fetchCart();
        } else {
            setCartItems([]);
        }
    }, [isAuthenticated, user]);

    const fetchCart = async () => {
        setLoading(true);
        try {
            const res = await cartAPI.getCart();
            setCartItems(res.data.data);
        } catch (err) {
            console.error('Failed to sync shopping cart items:', err);
        } finally {
            setLoading(false);
        }
    };

    const addToCart = async (productID, quantity) => {
        try {
            await cartAPI.addToCart({ productID, quantity });
            await fetchCart();
        } catch (err) {
            throw new Error(err.response?.data?.message || 'Failed to add item to cart.');
        }
    };

    const updateQuantity = async (productID, quantity) => {
        try {
            if (quantity <= 0) {
                await removeFromCart(productID);
            } else {
                await cartAPI.updateQuantity({ productID, quantity });
                await fetchCart();
            }
        } catch (err) {
            throw new Error(err.response?.data?.message || 'Failed to update item quantity.');
        }
    };

    const removeFromCart = async (productID) => {
        try {
            await cartAPI.removeFromCart(productID);
            await fetchCart();
        } catch (err) {
            throw new Error(err.response?.data?.message || 'Failed to remove item from cart.');
        }
    };

    const clearCart = () => {
        setCartItems([]);
    };

    // Derived values for cart header badge counts and subtotal costs
    const cartCount = cartItems.reduce((sum, item) => sum + item.Quantity, 0);
    const cartTotal = cartItems.reduce((sum, item) => sum + item.LineTotal, 0);

    const value = {
        cartItems,
        loading,
        cartCount,
        cartTotal,
        fetchCart,
        addToCart,
        updateQuantity,
        removeFromCart,
        clearCart
    };

    return (
        <CartContext.Provider value={value}>
            {children}
        </CartContext.Provider>
    );
};
