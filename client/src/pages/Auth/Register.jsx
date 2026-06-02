// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/pages/Auth/Register.jsx
// DESCRIPTION: RegisterPage component capturing username, email, password,
//              and customer profile columns to register new accounts.
// ============================================================================

import React, { useState, useContext } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import { AuthContext } from '../../context/AuthContext';

const Register = () => {
    const { register } = useContext(AuthContext);
    
    // Core user account details
    const [username, setUsername] = useState('');
    const [email, setEmail] = useState('');
    const [password, setPassword] = useState('');
    
    // Customer profile details
    const [firstName, setFirstName] = useState('');
    const [lastName, setLastName] = useState('');
    const [phone, setPhone] = useState('');
    const [billingAddress, setBillingAddress] = useState('');
    const [shippingAddress, setShippingAddress] = useState('');
    
    const [error, setError] = useState('');
    const [success, setSuccess] = useState('');
    const [loading, setLoading] = useState(false);
    const navigate = useNavigate();

    const handleCopyBilling = () => {
        setShippingAddress(billingAddress);
    };

    const handleSubmit = async (e) => {
        e.preventDefault();
        setError('');
        setSuccess('');
        setLoading(true);

        const payload = {
            username,
            email,
            password,
            firstName,
            lastName,
            phone: phone || null,
            billingAddress,
            shippingAddress
        };

        try {
            await register(payload);
            setSuccess('Registration successful! Redirecting to login page...');
            setTimeout(() => {
                navigate('/login');
            }, 2500);
        } catch (err) {
            setError(err.message || 'Registration failed. Please check your inputs.');
            setLoading(false);
        }
    };

    return (
        <div class="container d-flex justify-content-center align-items-center min-vh-100 py-5 animate-fade-in">
            <div class="col-lg-8 col-md-10 col-sm-12">
                <div class="card card-glass border-0 p-4 p-md-5">
                    <div class="text-center mb-4">
                        <h2 class="fw-bold text-gradient">Create an Account</h2>
                        <p class="text-secondary fs-7">Join SmartMart to browse catalog and place orders</p>
                    </div>

                    {error && (
                        <div class="alert alert-danger border-0 rounded-3 text-center fs-7" role="alert">
                            {error}
                        </div>
                    )}

                    {success && (
                        <div class="alert alert-success border-0 rounded-3 text-center fs-7" role="alert">
                            {success}
                        </div>
                    )}

                    <form onSubmit={handleSubmit}>
                        <h5 class="text-light mb-3 border-bottom border-secondary border-opacity-10 pb-2">1. Account Credentials</h5>
                        <div class="row mb-4">
                            <div class="col-md-6 mb-3 mb-md-0">
                                <label class="form-label text-light fs-7 fw-medium">Username</label>
                                <input 
                                    type="text" 
                                    class="form-control form-control-dark" 
                                    placeholder="johndoe"
                                    value={username}
                                    onChange={(e) => setUsername(e.target.value)}
                                    required 
                                />
                            </div>
                            <div class="col-md-6">
                                <label class="form-label text-light fs-7 fw-medium">Email Address</label>
                                <input 
                                    type="email" 
                                    class="form-control form-control-dark" 
                                    placeholder="john@example.com"
                                    value={email}
                                    onChange={(e) => setEmail(e.target.value)}
                                    required 
                                />
                            </div>
                        </div>

                        <div class="row mb-4">
                            <div class="col-md-12">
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
                        </div>

                        <h5 class="text-light mb-3 border-bottom border-secondary border-opacity-10 pb-2">2. Customer Profile</h5>
                        <div class="row mb-4">
                            <div class="col-md-6 mb-3 mb-md-0">
                                <label class="form-label text-light fs-7 fw-medium">First Name</label>
                                <input 
                                    type="text" 
                                    class="form-control form-control-dark" 
                                    placeholder="John"
                                    value={firstName}
                                    onChange={(e) => setFirstName(e.target.value)}
                                    required 
                                />
                            </div>
                            <div class="col-md-6">
                                <label class="form-label text-light fs-7 fw-medium">Last Name</label>
                                <input 
                                    type="text" 
                                    class="form-control form-control-dark" 
                                    placeholder="Doe"
                                    value={lastName}
                                    onChange={(e) => setLastName(e.target.value)}
                                    required 
                                />
                            </div>
                        </div>

                        <div class="row mb-4">
                            <div class="col-md-12">
                                <label class="form-label text-light fs-7 fw-medium">Phone Number (Optional)</label>
                                <input 
                                    type="text" 
                                    class="form-control form-control-dark" 
                                    placeholder="03001234567"
                                    value={phone}
                                    onChange={(e) => setPhone(e.target.value)}
                                    pattern="[0-9]*"
                                />
                            </div>
                        </div>

                        <div class="row mb-4">
                            <div class="col-md-12 mb-3">
                                <label class="form-label text-light fs-7 fw-medium">Billing Address</label>
                                <textarea 
                                    class="form-control form-control-dark" 
                                    placeholder="Street, City, State, Country"
                                    rows="2"
                                    value={billingAddress}
                                    onChange={(e) => setBillingAddress(e.target.value)}
                                    required 
                                />
                            </div>
                            
                            <div class="col-md-12 mb-2 d-flex align-items-center justify-content-between">
                                <label class="form-label text-light fs-7 fw-medium mb-0">Shipping Address</label>
                                <button 
                                    type="button" 
                                    onClick={handleCopyBilling}
                                    class="btn btn-sm btn-outline-secondary py-1 px-2 fs-8"
                                    disabled={!billingAddress}
                                >
                                    Copy Billing Address
                                </button>
                            </div>
                            <div class="col-md-12">
                                <textarea 
                                    class="form-control form-control-dark" 
                                    placeholder="Street, City, State, Country"
                                    rows="2"
                                    value={shippingAddress}
                                    onChange={(e) => setShippingAddress(e.target.value)}
                                    required 
                                />
                            </div>
                        </div>

                        <button 
                            type="submit" 
                            disabled={loading}
                            class="btn btn-premium w-100 py-2.5 mt-3 mb-2"
                        >
                            {loading ? 'Registering Account...' : 'Sign Up'}
                        </button>
                    </form>

                    <div class="text-center mt-3">
                        <p class="text-secondary fs-8 mb-0">
                            Already have an account? <Link to="/login" class="text-gradient fw-bold text-decoration-none">Sign In</Link>
                        </p>
                    </div>
                </div>
            </div>
        </div>
    );
};

export default Register;
