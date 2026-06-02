// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/components/Common/ProtectedRoute.jsx
// DESCRIPTION: Guard component evaluating login sessions and database role claims
// ============================================================================

import React, { useContext } from 'react';
import { Navigate, Outlet } from 'react-router-dom';
import { AuthContext } from '../../context/AuthContext';

/**
 * Route guard component.
 * @param {string[]} allowedRoles - Optional list of role names permitted to access this path
 */
const ProtectedRoute = ({ allowedRoles = [] }) => {
    const { isAuthenticated, hasRole, loading } = useContext(AuthContext);

    // Block render checks if authentication context is still initializing
    if (loading) {
        return (
            <div class="d-flex justify-content-center align-items-center min-vh-100 bg-dark">
                <div class="spinner-border text-primary" role="status"></div>
            </div>
        );
    }

    // Redirect to login if user session is absent
    if (!isAuthenticated) {
        return <Navigate to="/login" replace />;
    }

    // Redirect to root catalog list if user lacks the required database role privileges
    if (allowedRoles.length > 0 && !hasRole(allowedRoles)) {
        return <Navigate to="/" replace />;
    }

    // Render targeted sub-route if claims match
    return <Outlet />;
};

export default ProtectedRoute;
