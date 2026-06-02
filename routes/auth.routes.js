// ============================================================================
// PROJECT: SmartMart Backend
// FILE: routes/auth.routes.js
// DESCRIPTION: Routing paths for User Registration and Session Login
// ============================================================================

const express = require('express');
const router = express.Router();
const AuthController = require('../controllers/auth.controller');
const Validator = require('../middlewares/validator');

// Public endpoints
router.post('/register', Validator.validateRegister, AuthController.register);
router.post('/login', Validator.validateLogin, AuthController.login);

module.exports = router;
