// ============================================================================
// PROJECT: SmartMart Frontend (React + Vite)
// FILE: client/vite.config.js
// DESCRIPTION: Vite Configuration with dev port and backend api proxies
// ============================================================================

import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
    plugins: [react()],
    server: {
        port: 3000,                          // Dev server runs on http://localhost:3000
        host: true,                          // Expose to all network interfaces (needed for Docker port mapping)
        proxy: {
            // Proxies all '/api' requests to backend API (dynamic for Docker, falls back to localhost)
            '/api': {
                target: process.env.BACKEND_URL || 'http://localhost:5000',
                changeOrigin: true,
                secure: false
            }
        }
    }
});
