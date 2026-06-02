// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/App.jsx
// DESCRIPTION: Root routing module mapping endpoints to page components
//              and wrapping them in navigation headers/footers.
// ============================================================================

import React from 'react';
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';

// Shared Components
import Navbar from './components/Common/Navbar';
import Footer from './components/Common/Footer';
import ProtectedRoute from './components/Common/ProtectedRoute';

// Authentication Pages
import Login from './pages/Auth/Login';
import Register from './pages/Auth/Register';

// Customer Shop Pages
import Products from './pages/Shop/Products';
import ProductDetails from './pages/Shop/ProductDetails';
import Cart from './pages/Shop/Cart';
import Checkout from './pages/Shop/Checkout';

// User Dashboard Pages
import Orders from './pages/Customer/Orders';

// Administrative Dashboard Pages
import AdminDashboard from './pages/Admin/AdminDashboard';
import ReportsDashboard from './pages/Admin/ReportsDashboard';

// Custom CSS Styles
import './App.css';

const App = () => {
    return (
        <Router>
            <div class="d-flex flex-column min-vh-100" style={{ background: '#004643' }}>
                {/* Global Navigation Header */}
                <Navbar />

                {/* Main Content Router */}
                <main class="flex-grow-1">
                    <Routes>
                        {/* Public Catalog Routes */}
                        <Route path="/" element={<Products />} />
                        <Route path="/product/:id" element={<ProductDetails />} />
                        
                        {/* Public Authentication Routes */}
                        <Route path="/login" element={<Login />} />
                        <Route path="/register" element={<Register />} />

                        {/* Customer Protected Route Group */}
                        <Route element={<ProtectedRoute />}>
                            <Route path="/cart" element={<Cart />} />
                            <Route path="/checkout" element={<Checkout />} />
                            <Route path="/orders" element={<Orders />} />
                        </Route>

                        {/* Administrative Protected Route Group (Manager & DBA only) */}
                        <Route element={<ProtectedRoute allowedRoles={['Manager', 'DBA']} />}>
                            <Route path="/admin" element={<AdminDashboard />} />
                            <Route path="/admin/reports" element={<ReportsDashboard />} />
                        </Route>

                        {/* Fallback Catch-all -> Redirect to Catalog */}
                        <Route path="*" element={<Products />} />
                    </Routes>
                </main>

                {/* Global Page Footer */}
                <Footer />
            </div>
        </Router>
    );
};

export default App;
