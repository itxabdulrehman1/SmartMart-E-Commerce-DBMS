// ============================================================================
// PROJECT: SmartMart Backend
// FILE: repositories/user.repository.js
// DESCRIPTION: Data Access Object for Security.Users, Roles, and Sales.Customers
// ============================================================================

const { BaseRepository, sql } = require('./base.repository');
const { poolPromise } = require('../config/db');

class UserRepository extends BaseRepository {
    /**
     * Finds a user account by username.
     * @param {string} username
     * @returns {Promise<object|null>}
     */
    static async findByUsername(username) {
        const query = `
            SELECT u.*, c.CustomerID, c.FirstName, c.LastName
            FROM Security.Users u
            LEFT JOIN Sales.Customers c ON u.UserID = c.UserID
            WHERE u.Username = @Username
        `;
        const result = await this.executeQuery(query, {
            Username: { type: sql.VarChar(50), value: username }
        });
        return result.recordset[0] || null;
    }

    /**
     * Finds a user account by email.
     * @param {string} email
     * @returns {Promise<object|null>}
     */
    static async findByEmail(email) {
        const query = `
            SELECT UserID, Username, Email, IsActive 
            FROM Security.Users 
            WHERE Email = @Email
        `;
        const result = await this.executeQuery(query, {
            Email: { type: sql.VarChar(100), value: email }
        });
        return result.recordset[0] || null;
    }

    /**
     * Retrieves the roles associated with a user.
     * @param {number} userID
     * @returns {Promise<string[]>}
     */
    static async getUserRoles(userID) {
        const query = `
            SELECT r.RoleName 
            FROM Security.Roles r
            INNER JOIN Security.UserRoles ur ON r.RoleID = ur.RoleID
            WHERE ur.UserID = @UserID
        `;
        const result = await this.executeQuery(query, {
            UserID: { type: sql.Int, value: userID }
        });
        return result.recordset.map(row => row.RoleName);
    }

    /**
     * Creates a new user and customer profile inside a single transaction.
     * @param {object} userData - Username, Email, PasswordHash
     * @param {object} customerData - FirstName, LastName, Phone, BillingAddress, ShippingAddress
     * @returns {Promise<number>} - New UserID
     */
    static async registerUser(userData, customerData) {
        const pool = await poolPromise;
        const transaction = new sql.Transaction(pool);
        
        try {
            await transaction.begin();

            // 1. Insert User Account
            const userRequest = new sql.Request(transaction);
            userRequest.input('Username', sql.VarChar(50), userData.username);
            userRequest.input('Email', sql.VarChar(100), userData.email);
            userRequest.input('PasswordHash', sql.VarChar(256), userData.passwordHash);
            
            const userResult = await userRequest.query(`
                INSERT INTO Security.Users (Username, Email, PasswordHash, IsActive, CreatedAt)
                VALUES (@Username, @Email, @PasswordHash, 1, GETDATE());
                SELECT SCOPE_IDENTITY() AS UserID;
            `);
            const userID = parseInt(userResult.recordset[0].UserID, 10);

            // 2. Assign Default 'Customer' Role (RoleID = 1)
            const roleRequest = new sql.Request(transaction);
            roleRequest.input('UserID', sql.Int, userID);
            roleRequest.input('RoleID', sql.Int, 1);
            await roleRequest.query(`
                INSERT INTO Security.UserRoles (UserID, RoleID)
                VALUES (@UserID, @RoleID)
            `);

            // 3. Insert Customer Profile
            const customerRequest = new sql.Request(transaction);
            customerRequest.input('UserID', sql.Int, userID);
            customerRequest.input('FirstName', sql.NVarChar(50), customerData.firstName);
            customerRequest.input('LastName', sql.NVarChar(50), customerData.lastName);
            customerRequest.input('Phone', sql.VarChar(20), customerData.phone);
            customerRequest.input('BillingAddress', sql.NVarChar(500), customerData.billingAddress);
            customerRequest.input('ShippingAddress', sql.NVarChar(500), customerData.shippingAddress);
            
            await customerRequest.query(`
                INSERT INTO Sales.Customers (UserID, FirstName, LastName, Phone, BillingAddress, ShippingAddress, CreatedAt)
                VALUES (@UserID, @FirstName, @LastName, @Phone, @BillingAddress, @ShippingAddress, GETDATE())
            `);

            await transaction.commit();
            return userID;
        } catch (err) {
            await transaction.rollback();
            throw err;
        }
    }
}

module.exports = UserRepository;
