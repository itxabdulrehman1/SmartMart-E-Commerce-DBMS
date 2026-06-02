// ============================================================================
// PROJECT: SmartMart Backend
// FILE: services/auth.service.js
// DESCRIPTION: Service layer coordinating authentication and registration
// ============================================================================

const crypto = require('crypto');
const jwt = require('jsonwebtoken');
const UserRepository = require('../repositories/user.repository');
const jwtConfig = require('../config/jwt');
const Logger = require('../utils/logger');

class AuthService {
    /**
     * Hashes password using SHA-256 hex string matching database column structure.
     * @param {string} password
     * @returns {string} - Hex string of SHA-256 hash
     */
    static hashPassword(password) {
        return crypto.createHash('sha256').update(password).digest('hex');
    }

    /**
     * Authenticates a user login attempt.
     * @param {string} username
     * @param {string} password
     * @returns {Promise<object>} - { user, token }
     */
    static async login(username, password) {
        const user = await UserRepository.findByUsername(username);
        
        if (!user) {
            Logger.warn(`Failed login attempt for username: ${username}`, 'AUTH_LOGIN_FAIL');
            throw new Error('Invalid username or password.');
        }

        if (!user.IsActive) {
            Logger.warn(`Suspended user login attempt: ${username}`, 'AUTH_LOGIN_SUSPENDED', user.UserID);
            throw new Error('Account is suspended. Please contact support.');
        }

        // Validate password hash
        const inputHash = this.hashPassword(password);
        if (inputHash !== user.PasswordHash) {
            Logger.warn(`Incorrect password entered for user: ${username}`, 'AUTH_LOGIN_FAIL', user.UserID);
            throw new Error('Invalid username or password.');
        }

        // Retrieve database roles
        const roles = await UserRepository.getUserRoles(user.UserID);

        // Generate JWT token containing key payloads (UserID, Username, Roles, CustomerID)
        const payload = {
            userID: user.UserID,
            username: user.Username,
            customerID: user.CustomerID || null,
            roles: roles
        };

        const token = jwt.sign(payload, jwtConfig.secret, {
            expiresIn: jwtConfig.expiresIn
        });

        Logger.info(`User signed in successfully: ${username}`, 'AUTH_LOGIN_SUCCESS', user.UserID);

        return {
            token,
            user: {
                userID: user.UserID,
                username: user.Username,
                email: user.Email,
                customerID: user.CustomerID || null,
                roles: roles
            }
        };
    }

    /**
     * Registers a new customer and profile.
     * @param {object} userObj - Username, Email, Password
     * @param {object} customerObj - FirstName, LastName, Phone, BillingAddress, ShippingAddress
     * @returns {Promise<number>} - New UserID
     */
    static async register(userObj, customerObj) {
        // Enforce uniqueness constraints before committing database writes
        const existingUsername = await UserRepository.findByUsername(userObj.username);
        if (existingUsername) {
            throw new Error('Username is already taken.');
        }

        const existingEmail = await UserRepository.findByEmail(userObj.email);
        if (existingEmail) {
            throw new Error('Email is already registered.');
        }

        // Encrypt plain credentials prior to saving
        const passwordHash = this.hashPassword(userObj.password);
        
        const newUserID = await UserRepository.registerUser(
            { username: userObj.username, email: userObj.email, passwordHash },
            customerObj
        );

        Logger.info(`New user registered. ID: ${newUserID}`, 'AUTH_REGISTER_SUCCESS', newUserID);
        return newUserID;
    }
}

module.exports = AuthService;
