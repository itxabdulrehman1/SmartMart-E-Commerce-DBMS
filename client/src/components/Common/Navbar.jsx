// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/components/Common/Navbar.jsx
// DESCRIPTION: Main Navigation bar managing layout routing links and session signs
// ============================================================================

import React, { useContext } from 'react';
import { Link, NavLink, useNavigate } from 'react-router-dom';
import { AuthContext } from '../../context/AuthContext';
import { CartContext } from '../../context/CartContext';

const Navbar = () => {
    const { user, isAuthenticated, logout, hasRole } = useContext(AuthContext);
    const { cartCount } = useContext(CartContext);
    const navigate = useNavigate();

    const handleLogout = () => {
        logout();
        navigate('/login');
    };

    return (
        <nav class="navbar navbar-expand-lg navbar-dark navbar-custom py-3">
            <div class="container">
                <Link to="/" class="navbar-brand fw-bold fs-4 d-flex align-items-center text-gradient">
                    SmartMart
                </Link>
                
                <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#smartmartNav">
                    <span class="navbar-toggler-icon"></span>
                </button>

                <div class="collapse navbar-collapse" id="smartmartNav">
                    <ul class="navbar-nav me-auto mb-2 mb-lg-0 ms-lg-4">
                        <li class="nav-item">
                            <NavLink to="/" class="nav-link nav-link-custom">Shop Catalog</NavLink>
                        </li>
                        {isAuthenticated && (
                            <li class="nav-item">
                                <NavLink to="/orders" class="nav-link nav-link-custom">Order History</NavLink>
                            </li>
                        )}
                        {isAuthenticated && hasRole(['Manager', 'DBA']) && (
                            <li class="nav-item">
                                <NavLink to="/admin" class="nav-link nav-link-custom">Admin Console</NavLink>
                            </li>
                        )}
                    </ul>

                    <div class="d-flex align-items-center">
                        {isAuthenticated ? (
                            <>
                                <Link to="/cart" class="btn btn-premium-outline me-3 position-relative d-flex align-items-center">
                                    Shopping Cart
                                    {cartCount > 0 && (
                                        <span class="position-absolute top-0 start-100 translate-middle badge badge-premium">
                                            {cartCount}
                                        </span>
                                    )}
                                </Link>
                                <span class="text-light me-3 d-none d-lg-inline fs-7">
                                    Signed in as: <strong class="text-gradient">{user.username}</strong>
                                </span>
                                <button onClick={handleLogout} class="btn btn-danger btn-sm rounded-3">Sign Out</button>
                            </>
                        ) : (
                            <>
                                <Link to="/login" class="btn btn-premium-outline me-2">Sign In</Link>
                                <Link to="/register" class="btn btn-premium">Sign Up</Link>
                            </>
                        )}
                    </div>
                </div>
            </div>
        </nav>
    );
};

export default Navbar;
