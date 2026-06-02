// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/context/AuthContext.jsx
// DESCRIPTION: AuthContext provider coordinating login, token caching, and roles
// ============================================================================

import React, { createContext, useState, useEffect } from 'react';
import { authAPI } from '../services/api';

export const AuthContext = createContext();

export const AuthProvider = ({ children }) => {
    const [user, setUser] = useState(null);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        // Load cached credentials on startup
        const cachedUser = localStorage.getItem('user');
        const token = localStorage.getItem('token');
        if (cachedUser && token) {
            setUser(JSON.parse(cachedUser));
        }
        setLoading(false);
    }, []);

    const login = async (username, password) => {
        try {
            const res = await authAPI.login({ username, password });
            const { token, user: userData } = res.data.data;
            
            localStorage.setItem('token', token);
            localStorage.setItem('user', JSON.stringify(userData));
            setUser(userData);
            return userData;
        } catch (err) {
            const errorMsg = err.response?.data?.message || 'Login credentials invalid.';
            throw new Error(errorMsg);
        }
    };

    const register = async (payload) => {
        try {
            await authAPI.register(payload);
        } catch (err) {
            const errorMsg = err.response?.data?.message || 'Registration failed. Check inputs.';
            throw new Error(errorMsg);
        }
    };

    const logout = () => {
        localStorage.removeItem('token');
        localStorage.removeItem('user');
        setUser(null);
    };

    // Helper to evaluate if the current user possesses a required privilege role
    const hasRole = (rolesToCheck = []) => {
        if (!user || !user.roles) return false;
        return user.roles.some(role => rolesToCheck.includes(role));
    };

    const value = {
        user,
        loading,
        login,
        register,
        logout,
        hasRole,
        isAuthenticated: !!user
    };

    return (
        <AuthContext.Provider value={value}>
            {!loading && children}
        </AuthContext.Provider>
    );
};
