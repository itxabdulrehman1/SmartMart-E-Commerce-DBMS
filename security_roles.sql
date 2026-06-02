-- ============================================================================
-- PROJECT: SmartMart
-- DESCRIPTION: Database Security Configuration (RBAC Implementation)
-- TARGET ENGINE: SQL Server 2014
-- FILE: security_roles.sql
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. ROLE CREATION
-- ----------------------------------------------------------------------------
PRINT 'Creating database security roles...';
GO

-- Drop roles if they already exist
IF DATABASE_PRINCIPAL_ID('AdminRole') IS NOT NULL
    DROP ROLE AdminRole;
GO
IF DATABASE_PRINCIPAL_ID('ManagerRole') IS NOT NULL
    DROP ROLE ManagerRole;
GO
IF DATABASE_PRINCIPAL_ID('CustomerSupportRole') IS NOT NULL
    DROP ROLE CustomerSupportRole;
GO

-- Create database roles
CREATE ROLE AdminRole;
CREATE ROLE ManagerRole;
CREATE ROLE CustomerSupportRole;
GO

-- ----------------------------------------------------------------------------
-- 2. GRANT PERMISSIONS (AdminRole)
-- Description: AdminRole has administrative control over all custom database 
--              schemas, allowing full reading, modification, and execution.
-- ----------------------------------------------------------------------------
PRINT 'Configuring AdminRole permissions...';
GO

-- Grant control at schema boundaries
GRANT CONTROL ON SCHEMA::Security TO AdminRole;
GRANT CONTROL ON SCHEMA::Catalog TO AdminRole;
GRANT CONTROL ON SCHEMA::Sales TO AdminRole;
GRANT CONTROL ON SCHEMA::Audit TO AdminRole;
GO

-- ----------------------------------------------------------------------------
-- 3. GRANT PERMISSIONS (ManagerRole)
-- Description: ManagerRole has the capability to maintain products, update 
--              pricing structures, run reports, and inspect system audit logs.
-- ----------------------------------------------------------------------------
PRINT 'Configuring ManagerRole permissions...';
GO

-- Catalog management (Full read/write)
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::Catalog TO ManagerRole;

-- Sales management (Can read details, add orders, modify order properties)
GRANT SELECT, INSERT, UPDATE ON SCHEMA::Sales TO ManagerRole;

-- Security reading (To verify accounts/roles in reporting)
GRANT SELECT ON Security.Users TO ManagerRole;
GRANT SELECT ON Security.Roles TO ManagerRole;
GRANT SELECT ON Security.UserRoles TO ManagerRole;

-- Audit checking
GRANT SELECT ON SCHEMA::Audit TO ManagerRole;

-- Ability to run stored procedures/UDF functions
GRANT EXECUTE TO ManagerRole;
GO

-- ----------------------------------------------------------------------------
-- 4. GRANT PERMISSIONS (CustomerSupportRole)
-- Description: CustomerSupportRole has read-only access to catalogs and sales.
--              They can update order statuses (e.g. cancel, process refunds) but 
--              are forbidden from modifying financial transactions or catalog structures.
-- ----------------------------------------------------------------------------
PRINT 'Configuring CustomerSupportRole permissions...';
GO

-- Catalog viewing (Read-only)
GRANT SELECT ON SCHEMA::Catalog TO CustomerSupportRole;

-- Sales viewing (Read-only)
GRANT SELECT ON SCHEMA::Sales TO CustomerSupportRole;

-- Allow support to update order status columns (e.g., mark as processing/cancelled)
GRANT UPDATE ON Sales.Orders TO CustomerSupportRole;

-- Allow support to view basic customer profiles and credentials (without password visibility)
GRANT SELECT ON Sales.Customers TO CustomerSupportRole;
GRANT SELECT ON Security.Users TO CustomerSupportRole;
GO

-- ----------------------------------------------------------------------------
-- 5. REVOKE & DENY PERMISSIONS (Enforcing Least Privilege)
-- Description: Revoke direct DELETE privileges on critical tables from 
--              managers and support staff to enforce audit logs and soft status shifts.
-- ----------------------------------------------------------------------------
PRINT 'Applying Revocation restrictions...';
GO

-- Revoke direct row deletion privileges from ManagerRole on transaction tables
-- They must cancel orders via SP/Update instead of dropping records
REVOKE DELETE ON Sales.Orders FROM ManagerRole;
REVOKE DELETE ON Sales.OrderItems FROM ManagerRole;
REVOKE DELETE ON Sales.Payments FROM ManagerRole;

-- Deny CustomerSupportRole from viewing password hashes to protect credentials
DENY SELECT ON Security.Users (PasswordHash) TO CustomerSupportRole;

-- Revoke delete and insert permissions from CustomerSupportRole on Payments
-- Payments must only be processed through programmatic gateways
REVOKE INSERT, DELETE, UPDATE ON Sales.Payments FROM CustomerSupportRole;
GO

-- ----------------------------------------------------------------------------
-- 6. AUDIT CONFIGURATION (Granting execution to check status)
-- ----------------------------------------------------------------------------
-- Support needs to run the invoicing procedures
GRANT EXECUTE ON OBJECT::Sales.sp_GenerateInvoice TO CustomerSupportRole;
GRANT EXECUTE ON OBJECT::Sales.sp_GenerateInvoice TO ManagerRole;
GO
