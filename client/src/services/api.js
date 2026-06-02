// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/services/api.js
// DESCRIPTION: Axios API client wrappers with automated token interceptors
// ============================================================================

import axios from 'axios';

// Create central Axios instance pointing to proxied API routes
const API = axios.create({
    baseURL: '/api',
    headers: {
        'Content-Type': 'application/json'
    }
});

// Request Interceptor: Automatically injects JWT Bearer tokens to all secured calls
API.interceptors.request.use(
    (config) => {
        const token = localStorage.getItem('token');
        if (token) {
            config.headers['Authorization'] = `Bearer ${token}`;
        }
        return config;
    },
    (error) => {
        return Promise.reject(error);
    }
);

// Response Interceptor: Catches global authentication expiry errors (401/403)
API.interceptors.response.use(
    (response) => response,
    (error) => {
        if (error.response && (error.response.status === 401 || error.response.status === 403)) {
            // Clear expired claims to trigger page logout shifts
            localStorage.removeItem('token');
            localStorage.removeItem('user');
        }
        return Promise.reject(error);
    }
);

export const authAPI = {
    login: (credentials) => API.post('/auth/login', credentials),
    register: (payload) => API.post('/auth/register', payload)
};

export const catalogAPI = {
    getProducts: (categoryID) => API.get('/products', { params: { categoryID } }),
    getProduct: (id) => API.get(`/products/${id}`),
    getCategories: () => API.get('/categories'),
    addProduct: (payload) => API.post('/products', payload),
    updateStock: (id, payload) => API.post(`/products/${id}/stock`, payload)
};

export const cartAPI = {
    getCart: () => API.get('/cart'),
    addToCart: (payload) => API.post('/cart', payload),
    updateQuantity: (payload) => API.put('/cart', payload),
    removeFromCart: (productID) => API.delete(`/cart/${productID}`)
};

export const orderAPI = {
    checkout: (payload) => API.post('/orders/checkout', payload),
    cancelOrder: (id) => API.post(`/orders/${id}/cancel`),
    getHistory: () => API.get('/orders/history'),
    getInvoice: (id) => API.get(`/orders/${id}/invoice`),
    deleteOrder: (id) => API.delete(`/orders/${id}`)
};

export const analyticAPI = {
    getDashboard: () => API.get('/analytics/dashboard')
};

export default API;
