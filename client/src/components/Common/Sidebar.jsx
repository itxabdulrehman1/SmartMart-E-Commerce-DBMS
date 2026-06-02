// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/components/Common/Sidebar.jsx
// DESCRIPTION: Sidebar navigation component for Admin/Manager dashboard pages
// ============================================================================

import React from 'react';
import { NavLink } from 'react-router-dom';

const Sidebar = () => {
    return (
        <div class="sidebar-wrapper d-flex flex-column py-4">
            <div class="px-4 mb-4">
                <span class="text-uppercase text-secondary fw-bold letter-spacing-1 fs-8">Admin Navigation</span>
            </div>
            
            <NavLink to="/admin" end class="sidebar-link">
                <span class="me-2">📁</span> Operations Control
            </NavLink>
            
            <NavLink to="/admin/reports" class="sidebar-link">
                <span class="me-2">📊</span> Analytical Reports
            </NavLink>
            
            <div class="mt-auto px-4 text-center">
                <div class="card-glass p-2 border-0 bg-transparent text-secondary fs-8">
                    SmartMart Admin Engine v1.0.0
                </div>
            </div>
        </div>
    );
};

export default Sidebar;
