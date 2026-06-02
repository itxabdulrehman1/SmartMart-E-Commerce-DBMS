// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/pages/Auth/Login.jsx
// DESCRIPTION: LoginPage component capturing username/pass to sign in
// ============================================================================

import React, { useState, useContext } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import { AuthContext } from '../../context/AuthContext';

const Login = () => {
    const { login } = useContext(AuthContext);
    const [username, setUsername] = useState('');
    const [password, setPassword] = useState('');
    const [error, setError] = useState('');
    const [loading, setLoading] = useState(false);
    const navigate = useNavigate();

    const handleSubmit = async (e) => {
        e.preventDefault();
        setError('');
        setLoading(true);

        try {
            const userData = await login(username, password);
            // Redirect to Admin Panel if User is a DBA/Manager, otherwise to main catalog
            if (userData.roles.some(role => ['Manager', 'DBA'].includes(role))) {
                navigate('/admin');
            } else {
                navigate('/');
            }
        } catch (err) {
            setError(err.message || 'Authentication failed. Please verify credentials.');
        } finally {
            setLoading(false);
        }
    };

    return (
        <div class="container d-flex justify-content-center align-items-center min-vh-100 animate-fade-in">
            <div class="col-md-5 col-sm-8">
                <div class="card card-glass border-0 p-5">
                    <div class="text-center mb-4">
                        <h2 class="fw-bold text-gradient">Welcome back</h2>
                        <p class="text-secondary fs-7">Authenticate to access your SmartMart account</p>
                    </div>

                    {error && (
                        <div class="alert alert-danger border-0 rounded-3 text-center fs-7" role="alert">
                            {error}
                        </div>
                    )}

                    <form onSubmit={handleSubmit}>
                        <div class="mb-3">
                            <label class="form-label text-light fs-7 fw-medium">Username</label>
                            <input 
                                type="text" 
                                class="form-control form-control-dark" 
                                placeholder="Enter username"
                                value={username}
                                onChange={(e) => setUsername(e.target.value)}
                                required 
                            />
                        </div>

                        <div class="mb-4">
                            <label class="form-label text-light fs-7 fw-medium">Password</label>
                            <input 
                                type="password" 
                                class="form-control form-control-dark" 
                                placeholder="••••••••"
                                value={password}
                                onChange={(e) => setPassword(e.target.value)}
                                required 
                            />
                        </div>

                        <button 
                            type="submit" 
                            disabled={loading}
                            class="btn btn-premium w-100 py-2.5 mb-3"
                        >
                            {loading ? 'Authenticating...' : 'Sign In'}
                        </button>
                    </form>

                    <div class="text-center mt-3">
                        <p class="text-secondary fs-8">
                            Don't have an account? <Link to="/register" class="text-gradient fw-bold text-decoration-none">Sign Up</Link>
                        </p>
                    </div>
                </div>
            </div>
        </div>
    );
};

export default Login;
