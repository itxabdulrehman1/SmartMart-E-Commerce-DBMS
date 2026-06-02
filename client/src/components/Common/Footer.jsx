// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/components/Common/Footer.jsx
// DESCRIPTION: Clean aesthetic footer component
// ============================================================================

import React from 'react';

const Footer = () => {
    return (
        <footer class="py-4 mt-auto" style={{ background: 'rgba(0, 46, 43, 0.95)', borderTop: '1px solid rgba(240, 237, 229, 0.08)' }}>
            <div class="container text-center">
                <p class="mb-1 text-light fs-7">&copy; 2026 SmartMart. All rights reserved.</p>
                <small class="text-secondary fs-8">Advanced Database Management Systems (ADBMS) Semester Project</small>
            </div>
        </footer>
    );
};

export default Footer;
