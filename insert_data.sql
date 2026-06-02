-- ============================================================================
-- PROJECT: SmartMart
-- DESCRIPTION: Data Seeding Script (SQL DML)
-- TARGET ENGINE: SQL Server 2014
-- FILE: insert_data.sql
-- ============================================================================

-- Turn off counts to speed up insert batch execution
SET NOCOUNT ON;
GO

-- ----------------------------------------------------------------------------
-- 1. SEEDING SECURITY.ROLES
-- ----------------------------------------------------------------------------
PRINT 'Seeding Security.Roles...';
SET IDENTITY_INSERT Security.Roles ON;

INSERT INTO Security.Roles (RoleID, RoleName, Description) VALUES
(1, 'Customer', 'Standard Web customer with shopping cart access'),
(2, 'Seller', 'Vendor with inventory and product catalog rights'),
(3, 'Manager', 'Internal administrative review and warehouse operations manager'),
(4, 'DBA', 'Database owner with full schema and systems logging credentials');

SET IDENTITY_INSERT Security.Roles OFF;
GO

-- ----------------------------------------------------------------------------
-- 2. SEEDING SECURITY.USERS (50 Users)
-- ----------------------------------------------------------------------------
PRINT 'Seeding Security.Users...';
SET IDENTITY_INSERT Security.Users ON;

INSERT INTO Security.Users (UserID, Username, Email, PasswordHash, IsActive, CreatedAt) VALUES
(1, 'john_doe', 'john.doe@example.com', 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855', 1, '2026-01-10 09:30:00'),
(2, 'jane_smith', 'jane.smith@example.com', 'a2c4e680b1d3f5g7h9j0k2l4m6n8o0p2q4r6s8t0u2v4w6x8y0z2a4b6c8d0e2f4', 1, '2026-01-11 10:15:00'),
(3, 'alice_jones', 'alice.jones@example.com', 'b3d5f791c2e4g6i8k0m2o4q6s8u0w2y4a6c8e0g2i4k6m8o0q2s4u6w8y0z2a4b6', 1, '2026-01-12 11:00:00'),
(4, 'bob_brown', 'bob.brown@example.com', 'c4e6g802d3f5h7j9l1n3p5r7t9v1x3z5b7d9f1h3j5l7n9p1r3s5t7u9v1w3x5y7', 1, '2026-01-13 14:22:00'),
(5, 'charlie_green', 'charlie.green@example.com', 'd5f7h913e4g6i8j0l2n4p6r8t0v2x4z6b8d0f2h4j6l8n0p2r4s6t8u0v2w4x6y8', 1, '2026-01-14 15:40:00'),
(6, 'david_white', 'david.white@example.com', 'e6g8i024f5h7j9k1m3o5q7s9u1w3y5a7c9e1g3i5k7m9o1q3r5s7t9u1v3w5x7y9', 1, '2026-01-15 16:10:00'),
(7, 'emma_black', 'emma.black@example.com', 'f7h9j135g6i8k0l2n4p6r8t0v2x4z6a8c0e2g4i6k8m0o2q4s6t8u0v2w4x6y8z0', 1, '2026-01-16 17:35:00'),
(8, 'frank_miller', 'frank.miller@example.com', 'a8j0l246h7i9k1m3o5q7s9u1w3y5a7c9e1g3i5k7m9o1q3r5s7t9u1v3w5x7y9z1', 1, '2026-01-17 08:20:00'),
(9, 'grace_davis', 'grace.davis@example.com', 'b9k1m357i8j0l2n4p6r8t0v2x4z6a8c0e2g4i6k8m0o2q4s6t8u0v2w4x6y8z0a1', 1, '2026-01-18 09:12:00'),
(10, 'henry_wilson', 'henry.wilson@example.com', 'c0l2n468j9k1m3o5q7s9u1w3y5a7c9e1g3i5k7m9o1q3r5s7t9u1v3w5x7y9z1b2', 1, '2026-01-19 10:45:00'),
(11, 'isabella_taylor', 'isabella.taylor@example.com', 'd1m3o579k0l2n4p6r8t0v2x4z6a8c0e2g4i6k8m0o2q4s6t8u0v2w4x6y8z0a1c3', 1, '2026-01-20 11:30:00'),
(12, 'jack_anderson', 'jack.anderson@example.com', 'e2n4p680l1m3o5q7s9u1w3y5a7c9e1g3i5k7m9o1q3r5s7t9u1v3w5x7y9z1b2d4', 1, '2026-01-21 13:00:00'),
(13, 'karen_thomas', 'karen.thomas@example.com', 'f3o5q791m2n4p6r8t0v2x4z6a8c0e2g4i6k8m0o2q4s6t8u0v2w4x6y8z0a1c3e5', 1, '2026-01-22 14:15:00'),
(14, 'leo_jackson', 'leo.jackson@example.com', 'a4p6r802n3o5q7s9u1w3y5a7c9e1g3i5k7m9o1q3r5s7t9u1v3w5x7y9z1b2d4f6', 1, '2026-01-23 15:50:00'),
(15, 'mia_white', 'mia.white@example.com', 'b5q7s913o4p6r8t0v2x4z6a8c0e2g4i6k8m0o2q4s6t8u0v2w4x6y8z0a1c3e5g7', 1, '2026-01-24 16:40:00'),
(16, 'nathan_harris', 'nathan.harris@example.com', 'c6r8u024p5q7s9u1w3y5a7c9e1g3i5k7m9o1q3r5s7t9u1v3w5x7y9z1b2d4f6h8', 1, '2026-01-25 17:10:00'),
(17, 'olivia_martin', 'olivia.martin@example.com', 'd7s9v135q6r8t0v2x4z6a8c0e2g4i6k8m0o2q4s6t8u0v2w4x6y8z0a1c3e5g7i9', 1, '2026-01-26 09:05:00'),
(18, 'paul_garcia', 'paul.garcia@example.com', 'e8t0w246r7s9u1w3y5a7c9e1g3i5k7m9o1q3r5s7t9u1v3w5x7y9z1b2d4f6h8j0', 1, '2026-01-27 10:20:00'),
(19, 'quinn_martinez', 'quinn.martinez@example.com', 'f9u1x357s8t0v2x4z6a8c0e2g4i6k8m0o2q4s6t8u0v2w4x6y8z0a1c3e5g7i9k1', 1, '2026-01-28 11:45:00'),
(20, 'rachel_robinson', 'rachel.robinson@example.com', 'a0v2y468t9u1w3y5a7c9e1g3i5k7m9o1q3r5s7t9u1v3w5x7y9z1b2d4f6h8j0l2', 1, '2026-01-29 13:12:00'),
(21, 'samuel_clark', 'samuel.clark@example.com', 'b1w3z579u0v2x4z6a8c0e2g4i6k8m0o2q4s6t8u0v2w4x6y8z0a1c3e5g7i9k1m3', 1, '2026-01-30 14:50:00'),
(22, 'taylor_rodriguez', 'taylor.rodriguez@example.com', 'c2x4a680v1w3y5a7c9e1g3i5k7m9o1q3r5s7t9u1v3w5x7y9z1b2d4f6h8j0l2n4', 1, '2026-01-31 15:30:00'),
(23, 'victoria_lewis', 'victoria.lewis@example.com', 'd3y5b791w2x4z6a8c0e2g4i6k8m0o2q4s6t8u0v2w4x6y8z0a1c3e5g7i9k1m3o5', 1, '2026-02-01 16:15:00'),
(24, 'william_lee', 'william.lee@example.com', 'e4z6c802x3y5a7c9e1g3i5k7m9o1q3r5s7t9u1v3w5x7y9z1b2d4f6h8j0l2n4p6', 1, '2026-02-02 09:20:00'),
(25, 'zoey_walker', 'zoey.walker@example.com', 'f5a7d913y4z6a8c0e2g4i6k8m0o2q4s6t8u0v2w4x6y8z0a1c3e5g7i9k1m3o5q7', 1, '2026-02-03 10:40:00'),
(26, 'adam_hall', 'adam.hall@example.com', 'a6b8e024z5a7c9e1g3i5k7m9o1q3r5s7t9u1v3w5x7y9z1b2d4f6h8j0l2n4p6r8', 1, '2026-02-04 11:55:00'),
(27, 'bella_allen', 'bella.allen@example.com', 'b7c9f135a6b8c0e2g4i6k8m0o2q4s6t8u0v2w4x6y8z0a1c3e5g7i9k1m3o5q7s9', 1, '2026-02-05 13:25:00'),
(28, 'connor_young', 'connor.young@example.com', 'c8d0g246b7c9e1g3i5k7m9o1q3r5s7t9u1v3w5x7y9z1b2d4f6h8j0l2n4p6r8t0', 1, '2026-02-06 14:10:00'),
(29, 'diana_king', 'diana.king@example.com', 'd9e1h357c8d0f2g4i6k8m0o2q4s6t8u0v2w4x6y8z0a1c3e5g7i9k1m3o5q7s9u1', 1, '2026-02-07 15:45:00'),
(30, 'eli_wright', 'eli.wright@example.com', 'e0f2i468d9e1g3i5k7m9o1q3r5s7t9u1v3w5x7y9z1b2d4f6h8j0l2n4p6r8t0v2', 1, '2026-02-08 16:30:00'),
(31, 'fiona_lopez', 'fiona.lopez@example.com', 'f1g3j579e0f2h4j6k8m0o2q4s6t8u0v2w4x6y8z0a1c3e5g7i9k1m3o5q7s9u1w3', 1, '2026-02-09 17:15:00'),
(32, 'george_hill', 'george.hill@example.com', 'a2h4k680f1g3i5k7m9o1q3r5s7t9u1v3w5x7y9z1b2d4f6h8j0l2n4p6r8t0v2x4', 1, '2026-02-10 09:10:00'),
(33, 'hannah_scott', 'hannah.scott@example.com', 'b3i5l791g2h4j6l8n0p2q4s6t8u0v2w4x6y8z0a1c3e5g7i9k1m3o5q7s9u1w3y5', 1, '2026-02-11 10:35:00'),
(34, 'ian_green', 'ian.green@example.com', 'c4j6m802h3i5k7m9o1q3r5s7t9u1v3w5x7y9z1b2d4f6h8j0l2n4p6r8t0v2x4z6', 1, '2026-02-12 11:20:00'),
(35, 'julia_adams', 'julia.adams@example.com', 'd5k7n913i4j6l8n0p2r4q6s8t0v2w4x6y8z0a1c3e5g7i9k1m3o5q7s9u1w3y5a7', 1, '2026-02-13 13:40:00'),
(36, 'kevin_baker', 'kevin.baker@example.com', 'e6l8o024j5k7m9o1q3r5s7t9u1v3w5x7y9z1b2d4f6h8j0l2n4p6r8t0v2x4z6b8', 1, '2026-02-14 14:15:00'),
(37, 'lily_gonzalez', 'lily.gonzalez@example.com', 'f7m9p135k6l8n0p2r4t0s2u4v6w8x0z2a4c6e8g0i2k4m6o8q0s2u4w6y8z0a2c4', 1, '2026-02-15 15:55:00'),
(38, 'mason_nelson', 'mason.nelson@example.com', 'a8n0q246l7m9o1q3r5s7t9u1v3w5x7y9z1b2d4f6h8j0l2n4p6r8t0v2x4z6b8d0', 1, '2026-02-16 16:22:00'),
(39, 'nora_carter', 'nora.carter@example.com', 'b9o1r357m8n0p2r4t6s8u0v2x4z6a8c0e2g4i6k8m0o2q4s6t8u0v2w4x6y8z0a2', 1, '2026-02-17 17:05:00'),
(40, 'owen_mitchell', 'owen.mitchell@example.com', 'c0p2s468n9o1q3r5s7t9u1v3w5x7y9z1b2d4f6h8j0l2n4p6r8t0v2x4z6b8d0f2', 1, '2026-02-18 09:30:00'),
(41, 'penelope_perez', 'penelope.perez@example.com', 'd1q3t579o0p2r4t6u8v0x2z4a6c8e0g2i4k6m8o0q2s4u6w8y0z2a4b6c8e0g2i4', 1, '2026-02-19 10:15:00'),
(42, 'ryan_roberts', 'ryan.roberts@example.com', 'e2r4u680p1q3s5u7w9y1a3c5e7g9i1k3m5o7q9s1u3w5y7z9b1d3f5h7j9l1n3p5', 1, '2026-02-20 11:40:00'),
(43, 'stella_turner', 'stella.turner@example.com', 'f3s5v791q2r4t6v8x0z2a4c6e8g0i2k4m6o8q0s2u4w6y8z0a2c4e6g8i0k2m4o6', 1, '2026-02-21 13:10:00'),
(44, 'toby_phillips', 'toby.phillips@example.com', 'a4t6w802r3s5u7w9y1a3c5e7g9i1k3m5o7q9s1u3w5y7z9b1d3f5h7j9l1n3p5q7', 1, '2026-02-22 14:45:00'),
(45, 'violet_campbell', 'violet.campbell@example.com', 'b5u7x913s4t6v8x0z2a4c6e8g0i2k4m6o8q0s2u4w6y8z0a2c4e6g8i0k2m4o6q8', 1, '2026-02-23 15:20:00'),
(46, 'wyatt_parker', 'wyatt.parker@example.com', 'c6v8y024t5u7w9y1a3c5e7g9i1k3m5o7q9s1u3w5y7z9b1d3f5h7j9l1n3p5q7s9', 1, '2026-02-24 16:05:00'),
(47, 'xenia_evans', 'xenia.evans@example.com', 'd7w9z135u6v8x0z2a4c6e8g0i2k4m6o8q0s2u4w6y8z0a2c4e6g8i0k2m4o6q8t0', 1, '2026-02-25 16:50:00'),
(48, 'yusuf_edwards', 'yusuf.edwards@example.com', 'e8x0a246v7w9y1a3c5e7g9i1k3m5o7q9s1u3w5y7z9b1d3f5h7j9l1n3p5q7s9u1', 1, '2026-02-26 17:25:00'),
(49, 'zoe_collins', 'zoe.collins@example.com', 'f9y1b357w8x0z2a4c6e8g0i2k4m6o8q0s2u4w6y8z0a2c4e6g8i0k2m4o6q8t0v2', 1, '2026-02-27 09:00:00'),
(50, 'admin_user', 'admin.user@example.com', '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', 1, '2026-01-01 08:00:00');

SET IDENTITY_INSERT Security.Users OFF;
GO

-- ----------------------------------------------------------------------------
-- 3. SEEDING SECURITY.USERROLES (Assigned Roles to Users)
-- ----------------------------------------------------------------------------
PRINT 'Seeding Security.UserRoles...';
-- Assign Role 1 (Customer) to UserIDs 1 to 49, and Role 3 (Manager) to UserID 50
DECLARE @Counter INT = 1;
WHILE @Counter <= 49
BEGIN
    INSERT INTO Security.UserRoles (UserID, RoleID) VALUES (@Counter, 1);
    SET @Counter = @Counter + 1;
END;
INSERT INTO Security.UserRoles (UserID, RoleID) VALUES (50, 3);
GO

-- ----------------------------------------------------------------------------
-- 4. SEEDING SALES.CUSTOMERS (50 Customer Profiles mapped 1:1 to Users)
-- ----------------------------------------------------------------------------
PRINT 'Seeding Sales.Customers...';
SET IDENTITY_INSERT Sales.Customers ON;

INSERT INTO Sales.Customers (CustomerID, UserID, FirstName, LastName, Phone, BillingAddress, ShippingAddress, CreatedAt) VALUES
(1, 1, 'John', 'Doe', '5550101', '123 Elm St, New York, NY', '123 Elm St, New York, NY', '2026-01-10 09:30:00'),
(2, 2, 'Jane', 'Smith', '5550102', '456 Oak Ave, Boston, MA', '456 Oak Ave, Boston, MA', '2026-01-11 10:15:00'),
(3, 3, 'Alice', 'Jones', '5550103', '789 Pine Rd, Chicago, IL', '789 Pine Rd, Chicago, IL', '2026-01-12 11:00:00'),
(4, 4, 'Bob', 'Brown', '5550104', '321 Maple Dr, Houston, TX', '321 Maple Dr, Houston, TX', '2026-01-13 14:22:00'),
(5, 5, 'Charlie', 'Green', '5550105', '654 Cedar Ln, Miami, FL', '654 Cedar Ln, Miami, FL', '2026-01-14 15:40:00'),
(6, 6, 'David', 'White', '5550106', '987 Birch Blvd, Seattle, WA', '987 Birch Blvd, Seattle, WA', '2026-01-15 16:10:00'),
(7, 7, 'Emma', 'Black', '5550107', '159 Walnut Ct, Atlanta, GA', '159 Walnut Ct, Atlanta, GA', '2026-01-16 17:35:00'),
(8, 8, 'Frank', 'Miller', '5550108', '753 Ash Pl, Denver, CO', '753 Ash Pl, Denver, CO', '2026-01-17 08:20:00'),
(9, 9, 'Grace', 'Davis', '5550109', '852 Willow Way, Phoenix, AZ', '852 Willow Way, Phoenix, AZ', '2026-01-18 09:12:00'),
(10, 10, 'Henry', 'Wilson', '5550110', '963 Spruce St, Dallas, TX', '963 Spruce St, Dallas, TX', '2026-01-19 10:45:00'),
(11, 11, 'Isabella', 'Taylor', '5550111', '147 Cherry Rd, San Diego, CA', '147 Cherry Rd, San Diego, CA', '2026-01-20 11:30:00'),
(12, 12, 'Jack', 'Anderson', '5550112', '258 Poplar Dr, San Jose, CA', '258 Poplar Dr, San Jose, CA', '2026-01-21 13:00:00'),
(13, 13, 'Karen', 'Thomas', '5550113', '369 Hickory Ln, Austin, TX', '369 Hickory Ln, Austin, TX', '2026-01-22 14:15:00'),
(14, 14, 'Leo', 'Jackson', '5550114', '480 Cypress St, Columbus, OH', '480 Cypress St, Columbus, OH', '2026-01-23 15:50:00'),
(15, 15, 'Mia', 'White', '5550115', '591 Linden Blvd, Indianapolis, IN', '591 Linden Blvd, Indianapolis, IN', '2026-01-24 16:40:00'),
(16, 16, 'Nathan', 'Harris', '5550116', '602 Redwood Rd, Charlotte, NC', '602 Redwood Rd, Charlotte, NC', '2026-01-25 17:10:00'),
(17, 17, 'Olivia', 'Martin', '5550117', '713 Sycamore Pl, Detroit, MI', '713 Sycamore Pl, Detroit, MI', '2026-01-26 09:05:00'),
(18, 18, 'Paul', 'Garcia', '5550118', '824 Chestnut St, El Paso, TX', '824 Chestnut St, El Paso, TX', '2026-01-27 10:20:00'),
(19, 19, 'Quinn', 'Martinez', '5550119', '935 Magnolia Ave, Memphis, TN', '935 Magnolia Ave, Memphis, TN', '2026-01-28 11:45:00'),
(20, 20, 'Rachel', 'Robinson', '5550120', '106 Alder Dr, Baltimore, MD', '106 Alder Dr, Baltimore, MD', '2026-01-29 13:12:00'),
(21, 21, 'Samuel', 'Clark', '5550121', '217 Beechwood Ave, Portland, OR', '217 Beechwood Ave, Portland, OR', '2026-01-30 14:50:00'),
(22, 22, 'Taylor', 'Rodriguez', '5550122', '328 Cottonwood Blvd, Las Vegas, NV', '328 Cottonwood Blvd, Las Vegas, NV', '2026-01-31 15:30:00'),
(23, 23, 'Victoria', 'Lewis', '5550123', '439 Dogwood St, Nashville, TN', '439 Dogwood St, Nashville, TN', '2026-02-01 16:15:00'),
(24, 24, 'William', 'Lee', '5550124', '540 Douglas Fir Rd, Oklahoma City, OK', '540 Douglas Fir Rd, Oklahoma City, OK', '2026-02-02 09:20:00'),
(25, 25, 'Zoey', 'Walker', '5550125', '651 Hemlock Ave, Milwaukee, WI', '651 Hemlock Ave, Milwaukee, WI', '2026-02-03 10:40:00'),
(26, 26, 'Adam', 'Hall', '5550126', '762 Juniper St, Albuquerque, NM', '762 Juniper St, Albuquerque, NM', '2026-02-04 11:55:00'),
(27, 27, 'Bella', 'Allen', '5550127', '873 Larch Ave, Tucson, AZ', '873 Larch Ave, Tucson, AZ', '2026-02-05 13:25:00'),
(28, 28, 'Connor', 'Young', '5550128', '984 Locust Rd, Fresno, CA', '984 Locust Rd, Fresno, CA', '2026-02-06 14:10:00'),
(29, 29, 'Diana', 'King', '5550129', '195 Magnolia Blvd, Sacramento, CA', '195 Magnolia Blvd, Sacramento, CA', '2026-02-07 15:45:00'),
(30, 30, 'Eli', 'Wright', '5550130', '306 Oakwood Dr, Kansas City, MO', '306 Oakwood Dr, Kansas City, MO', '2026-02-08 16:30:00'),
(31, 31, 'Fiona', 'Lopez', '5550131', '417 Pecan Ln, Mesa, AZ', '417 Pecan Ln, Mesa, AZ', '2026-02-09 17:15:00'),
(32, 32, 'George', 'Hill', '5550132', '528 Persimmon St, Virginia Beach, VA', '528 Persimmon St, Virginia Beach, VA', '2026-02-10 09:10:00'),
(33, 33, 'Hannah', 'Scott', '5550133', '639 Redwood Dr, Atlanta, GA', '639 Redwood Dr, Atlanta, GA', '2026-02-11 10:35:00'),
(34, 34, 'Ian', 'Green', '5550134', '740 Sassafras Rd, Omaha, NE', '740 Sassafras Rd, Omaha, NE', '2026-02-12 11:20:00'),
(35, 35, 'Julia', 'Adams', '5550135', '851 Sweetgum Ave, Raleigh, NC', '851 Sweetgum Ave, Raleigh, NC', '2026-02-13 13:40:00'),
(36, 36, 'Kevin', 'Baker', '5550136', '962 Sycamore St, Miami, FL', '962 Sycamore St, Miami, FL', '2026-02-14 14:15:00'),
(37, 37, 'Lily', 'Gonzalez', '5550137', '173 Tupelo Rd, Tulsa, OK', '173 Tupelo Rd, Tulsa, OK', '2026-02-15 15:55:00'),
(38, 38, 'Mason', 'Nelson', '5550138', '284 Walnut Blvd, Oakland, CA', '284 Walnut Blvd, Oakland, CA', '2026-02-16 16:22:00'),
(39, 39, 'Nora', 'Carter', '5550139', '395 Willow Ave, Cleveland, OH', '395 Willow Ave, Cleveland, OH', '2026-02-17 17:05:00'),
(40, 40, 'Owen', 'Mitchell', '5550140', '506 Yellowwood Dr, Minneapolis, MN', '506 Yellowwood Dr, Minneapolis, MN', '2026-02-18 09:30:00'),
(41, 41, 'Penelope', 'Perez', '5550141', '617 Yew St, Arlington, TX', '617 Yew St, Arlington, TX', '2026-02-19 10:15:00'),
(42, 42, 'Ryan', 'Roberts', '5550142', '728 Alder Ave, Wichita, KS', '728 Alder Ave, Wichita, KS', '2026-02-20 11:40:00'),
(43, 43, 'Stella', 'Turner', '5550143', '839 Beech Rd, New Orleans, LA', '839 Beech Rd, New Orleans, LA', '2026-02-21 13:10:00'),
(44, 44, 'Toby', 'Phillips', '5550144', '940 Birchwood Ln, Tampa, FL', '940 Birchwood Ln, Tampa, FL', '2026-02-22 14:45:00'),
(45, 45, 'Violet', 'Campbell', '5550145', '151 Chestnut Ave, Honolulu, HI', '151 Chestnut Ave, Honolulu, HI', '2026-02-23 15:20:00'),
(46, 46, 'Wyatt', 'Parker', '5550146', '262 Dogwood Rd, Aurora, CO', '262 Dogwood Rd, Aurora, CO', '2026-02-24 16:05:00'),
(47, 47, 'Xenia', 'Evans', '5550147', '373 Elmwood Pl, Santa Ana, CA', '373 Elmwood Pl, Santa Ana, CA', '2026-02-25 16:50:00'),
(48, 48, 'Yusuf', 'Edwards', '5550148', '484 Fir St, St. Louis, MO', '484 Fir St, St. Louis, MO', '2026-02-26 17:25:00'),
(49, 49, 'Zoe', 'Collins', '5550149', '595 Hazel Ave, Pittsburgh, PA', '595 Hazel Ave, Pittsburgh, PA', '2026-02-27 09:00:00'),
(50, 50, 'System', 'Admin', '5559999', 'SmartMart Headquarters, NY', 'SmartMart Headquarters, NY', '2026-01-01 08:00:00');

SET IDENTITY_INSERT Sales.Customers OFF;
GO

-- ----------------------------------------------------------------------------
-- 5. SEEDING CATALOG.CATEGORIES (10 Categories)
-- ----------------------------------------------------------------------------
PRINT 'Seeding Catalog.Categories...';
SET IDENTITY_INSERT Catalog.Categories ON;

INSERT INTO Catalog.Categories (CategoryID, CategoryName, ParentCategoryID) VALUES
(1, 'Electronics', NULL),
(2, 'Home & Kitchen', NULL),
(3, 'Apparel & Fashion', NULL),
(4, 'Sports & Outdoors', NULL),
(5, 'Books & Media', NULL),
(6, 'Toys & Games', NULL),
(7, 'Automotive Accessories', NULL),
(8, 'Beauty & Health', NULL),
(9, 'Computers & Office', 1), -- Child of Electronics
(10, 'Smart Home Devices', 1); -- Child of Electronics

SET IDENTITY_INSERT Catalog.Categories OFF;
GO

-- ----------------------------------------------------------------------------
-- 6. SEEDING CATALOG.PRODUCTS (100 Products, 10 per category)
-- ----------------------------------------------------------------------------
PRINT 'Seeding Catalog.Products...';
SET IDENTITY_INSERT Catalog.Products ON;

-- Insertion batch for Category 1 (Electronics)
INSERT INTO Catalog.Products (ProductID, CategoryID, ProductName, SKU, Price, DiscountPrice, Description, JSONAttributes, IsDiscontinued, CreatedAt) VALUES
(1, 1, 'Sony WH-1000XM4 Headphones', 'ELEC-SONY-WH1004', 348.00, 298.00, 'Noise cancelling wireless headphones', '{"color":"Black","battery":"30h","type":"Over-Ear"}', 0, '2026-03-01'),
(2, 1, 'Apple AirPods Pro 2', 'ELEC-APPL-AIRP2', 249.00, NULL, 'Wireless earbuds with Active Noise Cancellation', '{"color":"White","chip":"H2","wireless":"true"}', 0, '2026-03-01'),
(3, 1, 'Samsung QLED 4K TV 55 Inch', 'ELEC-SAMS-QLED55', 899.99, 799.99, 'Smart TV with quantum dot technology', '{"resolution":"4K","refresh_rate":"120Hz"}', 0, '2026-03-02'),
(4, 1, 'Sony PlayStation 5 Console', 'ELEC-SONY-PS5', 499.99, NULL, 'Next generation video game console', '{"storage":"825GB SSD","color":"White"}', 0, '2026-03-02'),
(5, 1, 'Nintendo Switch OLED Model', 'ELEC-NINT-SWOLED', 349.99, NULL, 'Handheld gaming console with 7 inch OLED screen', '{"color":"Neon Red/Blue","storage":"64GB"}', 0, '2026-03-03'),
(6, 1, 'GoPro HERO11 Black Action Camera', 'ELEC-GOPR-H11B', 399.99, 349.99, 'Waterproof action camera with 5.3K video', '{"resolution":"5.3K","waterproof":"33ft"}', 0, '2026-03-03'),
(7, 1, 'Bose SoundLink Revolve+ II', 'ELEC-BOSE-SLRPII', 329.00, 279.00, 'Portable Bluetooth speaker with 360 sound', '{"color":"Lux Gray","battery":"17h"}', 0, '2026-03-04'),
(8, 1, 'Anker PowerCore 26800 Power Bank', 'ELEC-ANKR-PC268', 65.99, NULL, 'External battery pack with triple output ports', '{"capacity":"26800mAh","weight":"495g"}', 0, '2026-03-04'),
(9, 1, 'Kindle Paperwhite 16GB', 'ELEC-AMZN-KP16', 149.99, 129.99, 'E-reader with 6.8 inch screen and adjustable warm light', '{"storage":"16GB","waterproof":"IPX8"}', 0, '2026-03-05'),
(10, 1, 'Canon EOS Rebel T7 DSLR', 'ELEC-CANN-RT7', 479.00, NULL, 'Digital camera with 18-55mm lens kit', '{"sensor":"24.1MP APS-C","video":"1080p"}', 0, '2026-03-05');

-- Insertion batch for Category 2 (Home & Kitchen)
INSERT INTO Catalog.Products (ProductID, CategoryID, ProductName, SKU, Price, DiscountPrice, Description, JSONAttributes, IsDiscontinued, CreatedAt) VALUES
(11, 2, 'Instant Pot Duo 7-in-1', 'HOME-INST-DUO60', 99.99, 89.99, 'Electric pressure cooker and multi-cooker', '{"capacity":"6 Quart","power":"1000W"}', 0, '2026-03-06'),
(12, 2, 'Keurig K-Elite Coffee Maker', 'HOME-KEUR-KELITE', 189.99, 149.99, 'Single serve K-Cup pod coffee brewer', '{"color":"Brushed Slate","capacity":"75oz"}', 0, '2026-03-06'),
(13, 2, 'Ninja Professional Blender 1000W', 'HOME-NINJ-BL610', 89.99, NULL, 'Countertop blender for smoothies and purees', '{"power":"1000W","capacity":"72oz"}', 0, '2026-03-07'),
(14, 2, 'iRobot Roomba 694 Robot Vacuum', 'HOME-IROB-R694', 274.99, 199.99, 'Wi-Fi connected robotic vacuum cleaner', '{"suction":"Premium","battery":"90m"}', 0, '2026-03-07'),
(15, 2, 'Cuisinart 14-Cup Food Processor', 'HOME-CUIS-FP14', 249.99, 229.99, 'Large capacity electric food preparation utility', '{"capacity":"14-Cup","finish":"Stainless"}', 0, '2026-03-08'),
(16, 2, 'KitchenAid Artisan Series Stand Mixer', 'HOME-KAID-KSM150', 449.99, NULL, 'Tilted-head stand mixer with 5-quart bowl', '{"color":"Empire Red","capacity":"5-Quart"}', 0, '2026-03-08'),
(17, 2, 'COSORI Air Fryer Pro LE 5.0-Quart', 'HOME-COSO-AF50Q', 99.99, 84.99, 'Oil-free air cooker with 9 presets', '{"capacity":"5.0-Quart","temp_range":"170F-450F"}', 0, '2026-03-09'),
(18, 2, 'Brita Everyday Water Filter Pitcher', 'HOME-BRIT-EDP10', 32.99, NULL, '10-cup water filtration pitcher', '{"capacity":"10-Cup","filter":"Standard"}', 0, '2026-03-09'),
(19, 2, 'Dyson V8 Cordless Vacuum', 'HOME-DYSO-V8CV', 449.99, 399.99, 'Lightweight wireless stick vacuum', '{"weight":"5.6lbs","run_time":"40m"}', 0, '2026-03-10'),
(20, 2, 'T-fal Professional Nonstick 12-Piece Set', 'HOME-TFAL-PNS12', 129.99, NULL, 'Cookware set with thermal spot indicators', '{"material":"Aluminum","pieces":"12"}', 0, '2026-03-10');

-- Insertion batch for Category 3 (Apparel & Fashion)
INSERT INTO Catalog.Products (ProductID, CategoryID, ProductName, SKU, Price, DiscountPrice, Description, JSONAttributes, IsDiscontinued, CreatedAt) VALUES
(21, 3, 'Levis 501 Original Fit Jeans', 'APPR-LEVI-501M', 79.50, 59.99, 'Classic straight leg cotton jeans for men', '{"size":"32x32","color":"Indigo","material":"Cotton"}', 0, '2026-03-11'),
(22, 3, 'Nike Club Fleece Hoodie', 'APPR-NIKE-FLEECEH', 60.00, NULL, 'Warm brushed-back fleece pullover hoodie', '{"size":"L","color":"Carbon Heather"}', 0, '2026-03-11'),
(23, 3, 'Champion Heritage T-Shirt', 'APPR-CHAM-HERIT', 25.00, 18.00, 'Heavyweight classic graphic tee', '{"size":"M","color":"White","material":"100% Cotton"}', 0, '2026-03-12'),
(24, 3, 'Adidas Tiro Track Pants', 'APPR-ADID-TIROP', 50.00, NULL, 'Athletic training pants with ankle zippers', '{"size":"S","color":"Black/White"}', 0, '2026-03-12'),
(25, 3, 'Under Armour Tech Polo', 'APPR-UARM-TECHP', 45.00, 35.00, 'Quick-dry textured performance golf shirt', '{"size":"XL","color":"Navy Blue"}', 0, '2026-03-13'),
(26, 3, 'Carhartt Acrylic Watch Hat', 'APPR-CARH-WATCHH', 19.99, NULL, 'Classic rib-knit stretch acrylic beanie', '{"color":"Carhartt Brown","material":"Acrylic"}', 0, '2026-03-13'),
(27, 3, 'The North Face Resolve Jacket', 'APPR-TNF-RESOLVE', 100.00, 89.99, 'Waterproof windbreaker rain jacket with hood', '{"size":"L","color":"TNF Black"}', 0, '2026-03-14'),
(28, 3, 'Columbia Steens Mountain Fleece', 'APPR-COLM-STEENS', 60.00, 44.99, 'Full zip soft fleece jacket for outdoor wear', '{"size":"M","color":"Charcoal"}', 0, '2026-03-14'),
(29, 3, 'Hanes ComfortSoft Boxer Briefs (5-Pack)', 'APPR-HANE-CSBB5', 28.00, NULL, 'Cotton-rich tagless underwear pack', '{"size":"L","color":"Assorted"}', 0, '2026-03-15'),
(30, 3, 'Ray-Ban Classic Wayfarer Sunglasses', 'APPR-RBAN-WAYF', 163.00, 139.00, 'Polarized classic protective eyewear', '{"frame":"Acetate","lens":"Green Polarized"}', 0, '2026-03-15');

-- Insertion batch for Category 4 (Sports & Outdoors)
INSERT INTO Catalog.Products (ProductID, CategoryID, ProductName, SKU, Price, DiscountPrice, Description, JSONAttributes, IsDiscontinued, CreatedAt) VALUES
(31, 4, 'Hydro Flask Wide Mouth Bottle', 'SPRT-HYDR-WM32', 44.95, NULL, 'Vacuum insulated stainless steel water bottle', '{"capacity":"32oz","color":"Pacific"}', 0, '2026-03-16'),
(32, 4, 'Coleman Sundome Camping Tent', 'SPRT-COLE-SUND4', 89.99, 69.99, '4-person dome tent with rainfly setup', '{"capacity":"4-Person","color":"Green"}', 0, '2026-03-16'),
(33, 4, 'Spalding TF-150 Basketball', 'SPRT-SPAL-TF150', 24.99, NULL, 'Outdoor rubber play basketball, size 29.5', '{"size":"29.5 Inch","material":"Rubber"}', 0, '2026-03-17'),
(34, 4, 'Bowflex SelectTech 552 Dumbbells', 'SPRT-BOWF-ST552', 429.00, 379.00, 'Adjustable dial weight system set', '{"weight_range":"5-52.5lbs","count":"Pair"}', 0, '2026-03-17'),
(35, 4, 'Giro Fixture MIPS Bike Helmet', 'SPRT-GIRO-FIXMIP', 70.00, NULL, 'Universal fit mountain biking helmet', '{"color":"Matte Black","safety":"MIPS"}', 0, '2026-03-18'),
(36, 4, 'Fitbit Charge 5 Activity Tracker', 'SPRT-FITB-CHG5', 149.95, 119.95, 'Fitness tracker with built-in GPS and health indicators', '{"color":"Graphite/Black","battery":"7-Day"}', 0, '2026-03-18'),
(37, 4, 'CamelBak Classic Bike Hydration Pack', 'SPRT-CAML-CH2L', 65.00, NULL, 'Lightweight backpack containing 2L water bladder', '{"capacity":"2L","color":"Safety Yellow"}', 0, '2026-03-19'),
(38, 4, 'TriggerPoint GRID Foam Roller', 'SPRT-TRIG-GRIDFR', 39.99, 32.99, 'Hollow core EVA foam therapeutic massage roller', '{"length":"13 Inch","color":"Orange"}', 0, '2026-03-19'),
(39, 4, 'Wilson US Open Tennis Balls (Case)', 'SPRT-WILS-USTB', 95.00, NULL, 'Case of heavy duty pressurized tennis ball cans', '{"quantity":"24 Cans","surface":"Hard Court"}', 0, '2026-03-20'),
(40, 4, 'Intex Challenger K1 Kayak', 'SPRT-INTX-K1KY', 169.99, 139.99, 'Inflatable 1-person kayak with aluminum oar', '{"capacity":"220lbs","material":"Vinyl"}', 0, '2026-03-20');

-- Insertion batch for Category 5 (Books & Media)
INSERT INTO Catalog.Products (ProductID, CategoryID, ProductName, SKU, Price, DiscountPrice, Description, JSONAttributes, IsDiscontinued, CreatedAt) VALUES
(41, 5, 'Atomic Habits (Hardcover)', 'BOOK-ATOMIC-HABITS', 27.00, 16.20, 'Book on tiny changes for remarkable results', '{"author":"James Clear","pages":"320","genre":"Self-Help"}', 0, '2026-03-21'),
(42, 5, 'The Great Gatsby (Paperback)', 'BOOK-GREAT-GATSBY', 16.00, NULL, 'Classic novel set in the roaring twenties', '{"author":"F. Scott Fitzgerald","pages":"180","genre":"Fiction"}', 0, '2026-03-21'),
(43, 5, 'Sapiens (Paperback)', 'BOOK-SAPIENS-HAR', 22.99, 18.00, 'A brief history of humankind', '{"author":"Yuval Noah Harari","pages":"512","genre":"History"}', 0, '2026-03-22'),
(44, 5, 'Educated: A Memoir (Hardcover)', 'BOOK-EDUCATED-MEM', 28.00, NULL, 'A memoir on the struggle for self-invention', '{"author":"Tara Westover","pages":"352","genre":"Biography"}', 0, '2026-03-22'),
(45, 5, 'Where the Crawdads Sing (Paperback)', 'BOOK-CRAWDADS-SING', 18.00, 12.50, 'A murder mystery set in coastal marshes', '{"author":"Delia Owens","pages":"384","genre":"Mystery"}', 0, '2026-03-23'),
(46, 5, 'Thinking Fast and Slow (Paperback)', 'BOOK-THINK-FAST', 20.00, NULL, 'Insights on dual systems of thought processes', '{"author":"Daniel Kahneman","pages":"499","genre":"Psychology"}', 0, '2026-03-23'),
(47, 5, ' Dune (Hardcover Deluxe Edition)', 'BOOK-DUNE-DELUXE', 50.00, 39.99, 'Masterpiece epic science fiction novel set on Arrakis', '{"author":"Frank Herbert","pages":"688","genre":"Sci-Fi"}', 0, '2026-03-24'),
(48, 5, 'The Alchemist (Paperback)', 'BOOK-ALCHEMIST-PA', 16.99, NULL, 'Fable about following your personal dreams', '{"author":"Paulo Coelho","pages":"208","genre":"Philosophy"}', 0, '2026-03-24'),
(49, 5, 'A Game of Thrones (Boxed Set)', 'BOOK-GOT-BOXSET', 50.00, 42.50, 'Paperback series set of A Song of Ice and Fire', '{"author":"George R.R. Martin","genre":"Fantasy"}', 0, '2026-03-25'),
(50, 5, '1984 (Mass Market Paperback)', 'BOOK-1984-ORWELL', 9.99, NULL, 'Dystopian futuristic social science fiction novel', '{"author":"George Orwell","pages":"328","genre":"Dystopian"}', 0, '2026-03-25');

-- Insertion batch for Category 6 (Toys & Games)
INSERT INTO Catalog.Products (ProductID, CategoryID, ProductName, SKU, Price, DiscountPrice, Description, JSONAttributes, IsDiscontinued, CreatedAt) VALUES
(51, 6, 'LEGO Star Wars Millennium Falcon', 'TOY-LEGO-SWFALCON', 169.99, 149.99, 'Star Wars replica brick construction kit', '{"pieces":"1351","age_group":"9+"}', 0, '2026-03-26'),
(52, 6, 'Monopoly Classic Board Game', 'TOY-HASB-MONOPOLY', 21.99, NULL, 'Classic fast-dealing property trading game', '{"players":"2-6","age_group":"8+"}', 0, '2026-03-26'),
(53, 6, 'Catan Studio Settlers of Catan', 'TOY-CATN-BASE', 55.00, 44.00, 'Multiplayer tactical resource management game', '{"players":"3-4","play_time":"60m"}', 0, '2026-03-27'),
(54, 6, 'Nerf Elite 2.0 Commander Blaster', 'TOY-NERF-ELITE20', 14.99, NULL, 'Soft foam dart toy shooter gun blaster', '{"capacity":"6 Darts","range":"90ft"}', 0, '2026-03-27'),
(55, 6, 'Barbie Dreamhouse 2023 Edition', 'TOY-MATT-BDH23', 199.99, 179.99, '3-story fully equipped doll house playset', '{"height":"3ft","accessories":"75+"}', 0, '2026-03-28'),
(56, 6, 'Play-Doh Modeling Compound 24-Pack', 'TOY-HASB-PD24P', 20.99, NULL, 'Non-toxic modeling clay multi-color set', '{"colors":"24","weight":"3lbs"}', 0, '2026-03-28'),
(57, 6, 'Hot Wheels Gift Pack (20 Cars)', 'TOY-MATT-HW20P', 26.99, 22.99, 'Assortment set of 1:64 scale die-cast model cars', '{"scale":"1:64","count":"20"}', 0, '2026-03-29'),
(58, 6, 'Ravensburger Disney Villainous Game', 'TOY-RAVN-DVILL', 39.99, NULL, 'Asymmetric strategy board game for families', '{"players":"2-6","play_time":"45-60m"}', 0, '2026-03-29'),
(59, 6, 'Mattel Uno Card Game Classic', 'TOY-MATT-UNO', 9.99, NULL, 'Color matching number card game pack', '{"players":"2-10","age_group":"7+"}', 0, '2026-03-30'),
(60, 6, 'Fisher-Price Baby Rock-a-Stack', 'TOY-FPRC-RASTACK', 7.99, 5.99, 'Infant ring stacking coordination toy', '{"pieces":"5 Rings","age_group":"6m+"}', 0, '2026-03-30');

-- Insertion batch for Category 7 (Automotive Accessories)
INSERT INTO Catalog.Products (ProductID, CategoryID, ProductName, SKU, Price, DiscountPrice, Description, JSONAttributes, IsDiscontinued, CreatedAt) VALUES
(61, 7, 'NOCO Genius5 Smart Battery Charger', 'AUTO-NOCO-G5BC', 79.95, 69.95, '5-amp battery charger and maintainer', '{"amperage":"5A","voltage":"6V/12V"}', 0, '2026-04-01'),
(62, 7, 'Meguiars Gold Class Car Wash (1 Gal)', 'AUTO-MEGU-GCCW', 32.99, NULL, 'Premium foaming car wash soap gel', '{"capacity":"1 Gallon"}', 0, '2026-04-01'),
(63, 7, 'Chemical Guys InnerClean Interior Detailer', 'AUTO-CHEM-ICID', 16.99, NULL, 'Cleaning spray for dashboards, leather, and trim', '{"capacity":"16oz","scent":"Pineapple"}', 0, '2026-04-02'),
(64, 7, 'AstroAI Digital Tire Pressure Gauge', 'AUTO-ASTO-DTPG', 12.99, 9.99, 'Lighted nozzle tire monitoring reader gauge', '{"max_psi":"150 PSI","color":"Silver"}', 0, '2026-04-02'),
(65, 7, 'Rain-X Latitude Windshield Wiper (22")', 'AUTO-RNX-L22W', 19.99, NULL, 'Water repellency treated silicone wiper blade', '{"size":"22 Inch"}', 0, '2026-04-03'),
(66, 7, 'EPAuto Waterproof Trash Can', 'AUTO-EPAU-WPATC', 14.87, NULL, 'Hanging vehicle organizer storage bag', '{"capacity":"2 Gallon","color":"Black"}', 0, '2026-04-03'),
(67, 7, 'Motor Trend Flextough Rubber Floor Mats', 'AUTO-MTND-FTRFM', 39.99, 34.99, 'All-weather heavy duty automotive floor protection', '{"pieces":"4","material":"Rubber"}', 0, '2026-04-04'),
(68, 7, 'Anker Roav Smartcharge Bluetooth F2', 'AUTO-ANKR-F2FM', 29.99, NULL, 'FM transmitter and car charger with GPS finder', '{"ports":"2 USB","bluetooth":"4.2"}', 0, '2026-04-04'),
(69, 7, 'ThisWorx Car Vacuum Cleaner', 'AUTO-TWRX-CVC12', 39.99, 32.00, 'Handheld utility car vacuum with 16ft cord', '{"power":"12V DC","cord_length":"16ft"}', 0, '2026-04-05'),
(70, 7, 'Sylvania H11 Basic Halogen Bulb (Pair)', 'AUTO-SYLV-H11BP', 24.99, NULL, 'Replacement automotive headlamp bulb set', '{"fit":"H11","count":"2"}', 0, '2026-04-05');

-- Insertion batch for Category 8 (Beauty & Health)
INSERT INTO Catalog.Products (ProductID, CategoryID, ProductName, SKU, Price, DiscountPrice, Description, JSONAttributes, IsDiscontinued, CreatedAt) VALUES
(71, 8, 'CeraVe Hydrating Facial Cleanser (16oz)', 'BEAU-CERV-HFC16', 17.99, 15.50, 'Non-foaming face wash wash containing ceramides', '{"skin_type":"Dry","capacity":"16oz"}', 0, '2026-04-06'),
(72, 8, 'The Ordinary Niacinamide 10% + Zinc 1%', 'BEAU-ORDN-NZ30', 8.90, NULL, 'High mineral blemish control serum formula', '{"capacity":"30ml","type":"Serum"}', 0, '2026-04-06'),
(73, 8, 'Oral-B Pro 1000 Electric Toothbrush', 'BEAU-ORAL-P1000', 59.99, 49.99, 'Rechargeable electric toothbrush powered by Braun', '{"color":"White","timer":"2m"}', 0, '2026-04-07'),
(74, 8, 'Waterpik Aquarius Water Flosser', 'BEAU-WPIK-AQWF', 99.99, 79.99, 'Countertop pressurized oral irrigation system', '{"capacity":"22oz","settings":"10"}', 0, '2026-04-07'),
(75, 8, 'Revlon One-Step Hair Dryer Brush', 'BEAU-REVL-OSHD', 59.99, 39.99, 'Hot air volumizer blow dryer styling comb', '{"color":"Black/Pink","power":"1100W"}', 0, '2026-04-08'),
(76, 8, 'Oliplex No.3 Hair Perfector (3.3oz)', 'BEAU-OLAP-HP3', 30.00, NULL, 'Bond building repair pre-shampoo treatment', '{"capacity":"100ml","type":"Treatment"}', 0, '2026-04-08'),
(77, 8, 'Lalique Encre Noire EDT Spray (3.3oz)', 'BEAU-LALI-EN33', 125.00, 75.00, 'Mens classic woody aromatic fragrance spray', '{"capacity":"100ml","type":"Eau de Toilette"}', 0, '2026-04-09'),
(78, 8, 'Philips Norelco Shaver 3800', 'BEAU-PHIL-NS3800', 79.99, NULL, 'Wet/Dry electric shaver with pop-up trimmer', '{"battery":"60m","washable":"true"}', 0, '2026-04-09'),
(79, 8, 'Neutrogena Hydro Boost Water Gel', 'BEAU-NEUT-HBWG', 22.99, 17.99, 'Hyaluronic acid containing facial moisturizer', '{"capacity":"1.7oz","type":"Gel"}', 0, '2026-04-10'),
(80, 8, 'L Occitane Shea Butter Hand Cream', 'BEAU-LOCC-SBHC', 30.00, NULL, 'Nourishing dry skin hand protective cream balm', '{"capacity":"5.2oz","ingredients":"20% Shea"}', 0, '2026-04-10');

-- Insertion batch for Category 9 (Computers & Office - Child of Electronics)
INSERT INTO Catalog.Products (ProductID, CategoryID, ProductName, SKU, Price, DiscountPrice, Description, JSONAttributes, IsDiscontinued, CreatedAt) VALUES
(81, 9, 'Dell UltraSharp 27 Inch Monitor', 'COMP-DELL-U2723', 499.99, 449.99, 'IPS monitor with USB-C hub connectivity', '{"size":"27 Inch","resolution":"4K UHD"}', 0, '2026-04-11'),
(82, 9, 'Logitech MX Master 3S Mouse', 'COMP-LOGI-MXM3S', 99.99, NULL, 'Wireless ergonomic business office mouse', '{"color":"Graphite","dpi":"8000"}', 0, '2026-04-11'),
(83, 9, 'Keychron K2 Mechanical Keyboard', 'COMP-KEYC-K2MK', 89.99, 79.99, 'Tenkeyless wireless mechanical keyboard', '{"switch_type":"Gateron Brown","backlight":"RGB"}', 0, '2026-04-12'),
(84, 9, 'HP LaserJet Pro M404dn Printer', 'COMP-HPLJ-M404', 299.00, NULL, 'Monochrome office laser printer with duplexing', '{"speed":"40ppm","connection":"Ethernet/USB"}', 0, '2026-04-12'),
(85, 9, 'WD My Passport 2TB External HDD', 'COMP-WD-MYP2TB', 79.99, 69.99, 'Portable USB 3.0 external backup drive', '{"capacity":"2TB","color":"Black"}', 0, '2026-04-13'),
(86, 9, 'Apple MacBook Air 13 M2', 'COMP-APPL-MBA13', 1099.00, 999.00, 'Lightweight laptop with M2 chip, 8GB RAM', '{"storage":"256GB SSD","color":"Space Gray"}', 0, '2026-04-13'),
(87, 9, 'ASUS ROG Strix GeForce RTX 4070', 'COMP-ASUS-RTX407', 699.99, NULL, 'Gaming graphics processing unit card', '{"vram":"12GB GDDR6X","ports":"HDMI/DP"}', 0, '2026-04-14'),
(88, 9, 'TP-Link Deco AX3000 Mesh Wi-Fi (3-Pack)', 'COMP-TPLK-DAX3K', 249.99, 219.99, 'Whole home coverage dual band routers set', '{"coverage":"6500sqft","speed":"3Gbps"}', 0, '2026-04-14'),
(89, 9, 'Sceptre 24 Inch Gaming Monitor', 'COMP-SCEP-E248W', 119.99, 99.99, 'FHD gaming monitor with built-in speakers', '{"size":"24 Inch","refresh_rate":"75Hz"}', 0, '2026-04-15'),
(90, 9, 'Blue Yeti USB Microphone', 'COMP-BLUE-YETI', 129.99, NULL, 'Multi-pattern desktop recording microphone', '{"color":"Silver","connection":"USB"}', 0, '2026-04-15');

-- Insertion batch for Category 10 (Smart Home Devices - Child of Electronics)
INSERT INTO Catalog.Products (ProductID, CategoryID, ProductName, SKU, Price, DiscountPrice, Description, JSONAttributes, IsDiscontinued, CreatedAt) VALUES
(91, 10, 'Amazon Echo Dot 5th Gen', 'SMRT-AMZN-ED5', 49.99, 39.99, 'Compact smart speaker with Alexa assistant', '{"color":"Charcoal","assistant":"Alexa"}', 0, '2026-04-16'),
(92, 10, 'Google Nest Learning Thermostat', 'SMRT-GOOG-NLT3', 249.00, 219.00, 'Wi-Fi enabled programmable smart thermostat', '{"finish":"Stainless Steel","generation":"3rd"}', 0, '2026-04-16'),
(93, 10, 'Ring Video Doorbell Plus', 'SMRT-RING-VDBP', 179.99, NULL, 'HD camera security doorbell with motion detection', '{"resolution":"1536p","power":"Battery/Wired"}', 0, '2026-04-17'),
(94, 10, 'Philips Hue White/Color Starter Kit', 'SMRT-HUE-WCSK', 199.99, 169.99, 'Smart bulb kit containing Hue bridge interface', '{"count":"3 Bulbs","socket":"E26"}', 0, '2026-04-17'),
(95, 10, 'TP-Link Kasa Smart Plug (4-Pack)', 'SMRT-KASA-HS103', 29.99, NULL, 'Wi-Fi outlet outlets adapter control keys', '{"count":"4 Plugs","max_load":"15A"}', 0, '2026-04-18'),
(96, 10, 'August Smart Lock Pro 3rd Gen', 'SMRT-AUG-SLP3G', 229.99, 199.99, 'Bluetooth enabled door lock cylinder adapter', '{"color":"Silver","connection":"Bluetooth/Wi-Fi"}', 0, '2026-04-18'),
(97, 10, 'Wyze Cam v3 Smart Security Camera', 'SMRT-WYZE-C3', 34.99, NULL, 'Mini indoor/outdoor wired night vision camera', '{"resolution":"1080p","waterproof":"IP65"}', 0, '2026-04-19'),
(98, 10, 'Lutron Caseta Smart Dimmer Switch', 'SMRT-LUTR-SCDS', 69.95, 59.95, 'In-wall dimmer switch with remote transmitter', '{"wattage":"150W LED","color":"White"}', 0, '2026-04-19'),
(99, 10, 'Eufy Security Smart Lock Touch', 'SMRT-EUFY-SLT', 259.99, NULL, 'Biometric fingerprint keyless entry bolt lock', '{"color":"Black","battery":"12-Month"}', 0, '2026-04-20'),
(100, 10, 'Sonos One (Gen 2) Smart Speaker', 'SMRT-SONO-SONE2', 219.00, 199.00, 'Smart speaker optimized for multi-room audio', '{"color":"White","assistant":"Alexa/Google"}', 0, '2026-04-20');

SET IDENTITY_INSERT Catalog.Products OFF;
GO

-- ----------------------------------------------------------------------------
-- 7. SEEDING CATALOG.INVENTORY (100 Inventory entries linked 1:1 to Products)
-- ----------------------------------------------------------------------------
PRINT 'Seeding Catalog.Inventory...';
SET IDENTITY_INSERT Catalog.Inventory ON;

DECLARE @ProdCounter INT = 1;
DECLARE @Stock INT;
DECLARE @Reorder INT = 15;
DECLARE @Aisle VARCHAR(50);

WHILE @ProdCounter <= 100
BEGIN
    -- Determine pseudo-random stock levels based on product ID
    SET @Stock = (@ProdCounter * 7 + 13) % 150 + 20;
    -- Determine warehouse placement zone
    SET @Aisle = 'Aisle-' + CAST(((@ProdCounter - 1) / 10) + 1 AS VARCHAR(10)) + '-Shelf-' + CHAR(65 + (@ProdCounter % 5));
    
    INSERT INTO Catalog.Inventory (InventoryID, ProductID, StockLevel, ReorderPoint, WarehouseLocation, LastUpdatedAt)
    VALUES (@ProdCounter, @ProdCounter, @Stock, @Reorder, @Aisle, '2026-05-01');
    
    SET @ProdCounter = @ProdCounter + 1;
END;

SET IDENTITY_INSERT Catalog.Inventory OFF;
GO

-- ----------------------------------------------------------------------------
-- 8. SEEDING SALES.ORDERS (200 Orders, linked to Customers 1-49)
-- ----------------------------------------------------------------------------
PRINT 'Seeding Sales.Orders...';
SET IDENTITY_INSERT Sales.Orders ON;

-- Helper list of subtotal amounts. Total = SubTotal + Tax (8%) + Shipping (Flat 10)
-- Total calculations are evaluated at database level by the computed TotalAmount column.
INSERT INTO Sales.Orders (OrderID, CustomerID, OrderDate, OrderStatus, SubTotal, TaxAmount, ShippingCost) VALUES
(1, 1, '2026-04-20 10:00:00', 'Paid', 298.00, 23.84, 10.00),
(2, 2, '2026-04-20 11:30:00', 'Shipped', 149.99, 12.00, 10.00),
(3, 3, '2026-04-20 12:15:00', 'Paid', 84.99, 6.80, 10.00),
(4, 4, '2026-04-20 14:00:00', 'Paid', 44.00, 3.52, 10.00),
(5, 5, '2026-04-21 09:45:00', 'Paid', 399.99, 32.00, 10.00),
(6, 6, '2026-04-21 11:20:00', 'Paid', 16.20, 1.30, 10.00),
(7, 7, '2026-04-21 13:00:00', 'Paid', 149.99, 12.00, 10.00),
(8, 8, '2026-04-21 15:40:00', 'Paid', 69.95, 5.60, 10.00),
(9, 9, '2026-04-22 10:10:00', 'Paid', 39.99, 3.20, 10.00),
(10, 10, '2026-04-22 12:50:00', 'Paid', 15.50, 1.24, 10.00);

-- Procedural loop adding remaining orders to satisfy 200 orders requirement.
-- Orders will be distributed across the 49 customers over sequential days.
DECLARE @OrdId INT = 11;
DECLARE @CustID INT;
DECLARE @Sub DECIMAL(12,2);
DECLARE @Tax DECIMAL(12,2);
DECLARE @Ship DECIMAL(12,2) = 10.00;
DECLARE @OrdDate DATETIME = '2026-04-23 09:00:00';
DECLARE @Status VARCHAR(20);

WHILE @OrdId <= 200
BEGIN
    SET @CustID = (@OrdId % 49) + 1; -- Map to CustomerID 1 to 49
    SET @Sub = (@OrdId * 13 + 37) % 500 + 15; -- Variable subtotals
    SET @Tax = @Sub * 0.08; -- 8% tax calculation
    SET @Status = CASE WHEN @OrdId % 15 = 0 THEN 'Pending' 
                       WHEN @OrdId % 15 = 1 THEN 'Cancelled'
                       WHEN @OrdId % 15 = 2 THEN 'Processing'
                       ELSE 'Paid' END;
                       
    INSERT INTO Sales.Orders (OrderID, CustomerID, OrderDate, OrderStatus, SubTotal, TaxAmount, ShippingCost)
    VALUES (@OrdId, @CustID, @OrdDate, @Status, @Sub, @Tax, @Ship);
    
    SET @OrdDate = DATEADD(HOUR, 2, @OrdDate); -- Move date forward
    SET @OrdId = @OrdId + 1;
END;

SET IDENTITY_INSERT Sales.Orders OFF;
GO

-- ----------------------------------------------------------------------------
-- 9. SEEDING SALES.PAYMENTS (Associated 1:1 with Paid/Shipped Orders)
-- ----------------------------------------------------------------------------
PRINT 'Seeding Sales.Payments...';
SET IDENTITY_INSERT Sales.Payments ON;

-- Extract order details and write payment records for all processed orders
DECLARE @OrderLoop INT = 1;
DECLARE @PayStatus VARCHAR(20);
DECLARE @Method VARCHAR(50);
DECLARE @Ref VARCHAR(100);
DECLARE @OrderSubTotal DECIMAL(12,2);
DECLARE @OrderTax DECIMAL(12,2);
DECLARE @OrderTotal DECIMAL(12,2);
DECLARE @OrderStatusVal VARCHAR(20);

WHILE @OrderLoop <= 200
BEGIN
    SELECT 
        @OrderStatusVal = OrderStatus,
        @OrderSubTotal = SubTotal,
        @OrderTax = TaxAmount
    FROM Sales.Orders WHERE OrderID = @OrderLoop;
    
    SET @OrderTotal = @OrderSubTotal + @OrderTax + 10.00; -- Sub + Tax + Ship
    
    IF @OrderStatusVal IN ('Paid', 'Shipped', 'Processing')
    BEGIN
        SET @PayStatus = 'Success';
        SET @Method = CASE WHEN @OrderLoop % 4 = 0 THEN 'CreditCard' 
                           WHEN @OrderLoop % 4 = 1 THEN 'PayPal'
                           WHEN @OrderLoop % 4 = 2 THEN 'BankTransfer'
                           ELSE 'Crypto' END;
        SET @Ref = 'TXN-REF-' + CAST((100000 + @OrderLoop) AS VARCHAR(20)) + '-XYZ';
        
        INSERT INTO Sales.Payments (PaymentID, OrderID, PaymentMethod, TransactionReference, AmountPaid, PaymentStatus, PaymentDate)
        VALUES (@OrderLoop, @OrderLoop, @Method, @Ref, @OrderTotal, @PayStatus, DATEADD(MINUTE, 10, '2026-04-20 10:00:00'));
    END
    ELSE IF @OrderStatusVal = 'Pending'
    BEGIN
        SET @PayStatus = 'Pending';
        SET @Method = 'CreditCard';
        SET @Ref = 'TXN-REF-PEND-' + CAST((200000 + @OrderLoop) AS VARCHAR(20));
        
        INSERT INTO Sales.Payments (PaymentID, OrderID, PaymentMethod, TransactionReference, AmountPaid, PaymentStatus, PaymentDate)
        VALUES (@OrderLoop, @OrderLoop, @Method, @Ref, @OrderTotal, @PayStatus, DATEADD(MINUTE, 10, '2026-04-20 10:00:00'));
    END
    -- Skip Cancelled orders (no payment)
    
    SET @OrderLoop = @OrderLoop + 1;
END;

SET IDENTITY_INSERT Sales.Payments OFF;
GO

-- ----------------------------------------------------------------------------
-- 10. SEEDING SALES.ORDERITEMS (500 Line Items distributing Products 1-100)
-- ----------------------------------------------------------------------------
PRINT 'Seeding Sales.OrderItems...';
SET IDENTITY_INSERT Sales.OrderItems ON;

-- Define explicit items for the first 10 orders to match their exact subtotal sums:
-- Order 1: SubTotal 298.00 (Product 1 = 298.00)
INSERT INTO Sales.OrderItems (OrderItemID, OrderID, ProductID, Quantity, UnitPrice, Discount) VALUES
(1, 1, 1, 1, 298.00, 0.00);
-- Order 2: SubTotal 149.99 (Product 9 = 129.99 + Flat Shipping etc, wait, let's keep it exact: Product 12 = 149.99)
INSERT INTO Sales.OrderItems (OrderItemID, OrderID, ProductID, Quantity, UnitPrice, Discount) VALUES
(2, 2, 12, 1, 149.99, 0.00);
-- Order 3: SubTotal 84.99 (Product 17 = 84.99)
INSERT INTO Sales.OrderItems (OrderItemID, OrderID, ProductID, Quantity, UnitPrice, Discount) VALUES
(3, 3, 17, 1, 84.99, 0.00);
-- Order 4: SubTotal 44.00 (Product 53 = 44.00)
INSERT INTO Sales.OrderItems (OrderItemID, OrderID, ProductID, Quantity, UnitPrice, Discount) VALUES
(4, 4, 53, 1, 44.00, 0.00);
-- Order 5: SubTotal 399.99 (Product 19 = 399.99)
INSERT INTO Sales.OrderItems (OrderItemID, OrderID, ProductID, Quantity, UnitPrice, Discount) VALUES
(5, 5, 19, 1, 399.99, 0.00);
-- Order 6: SubTotal 16.20 (Product 41 = 16.20)
INSERT INTO Sales.OrderItems (OrderItemID, OrderID, ProductID, Quantity, UnitPrice, Discount) VALUES
(6, 6, 41, 1, 16.20, 0.00);
-- Order 7: SubTotal 149.99 (Product 51 = 149.99)
INSERT INTO Sales.OrderItems (OrderItemID, OrderID, ProductID, Quantity, UnitPrice, Discount) VALUES
(7, 7, 51, 1, 149.99, 0.00);
-- Order 8: SubTotal 69.95 (Product 61 = 69.95)
INSERT INTO Sales.OrderItems (OrderItemID, OrderID, ProductID, Quantity, UnitPrice, Discount) VALUES
(8, 8, 61, 1, 69.95, 0.00);
-- Order 9: SubTotal 39.99 (Product 75 = 39.99)
INSERT INTO Sales.OrderItems (OrderItemID, OrderID, ProductID, Quantity, UnitPrice, Discount) VALUES
(9, 9, 75, 1, 39.99, 0.00);
-- Order 10: SubTotal 15.50 (Product 71 = 15.50)
INSERT INTO Sales.OrderItems (OrderItemID, OrderID, ProductID, Quantity, UnitPrice, Discount) VALUES
(10, 10, 71, 1, 15.50, 0.00);

-- Generate lines 11 to 500 to link all 200 orders to various products.
-- Enforce constraints: UNIQUE(OrderID, ProductID) by using deterministic calculations.
DECLARE @ItemCounter INT = 11;
DECLARE @TargetOrderID INT;
DECLARE @TargetProductID INT;
DECLARE @Qty INT;
DECLARE @UPrice DECIMAL(12,2);
DECLARE @ProductBasePrice DECIMAL(12,2);
DECLARE @ProductDiscPrice DECIMAL(12,2);

WHILE @ItemCounter <= 500
BEGIN
    -- Calculate target OrderID (distribute evenly over orders 11 to 200)
    SET @TargetOrderID = 11 + ((@ItemCounter - 11) % 190);
    
    -- Calculate target ProductID (use offset to prevent order-product duplicates)
    SET @TargetProductID = 1 + (((@ItemCounter - 11) + (@TargetOrderID * 3)) % 100);
    
    -- Retrieve historical price details from Product catalog
    SELECT 
        @ProductBasePrice = Price,
        @ProductDiscPrice = DiscountPrice
    FROM Catalog.Products WHERE ProductID = @TargetProductID;
    
    SET @UPrice = COALESCE(@ProductDiscPrice, @ProductBasePrice);
    SET @Qty = ((@ItemCounter * 3 + 7) % 3) + 1; -- Quantity 1, 2, or 3
    
    INSERT INTO Sales.OrderItems (OrderItemID, OrderID, ProductID, Quantity, UnitPrice, Discount)
    VALUES (@ItemCounter, @TargetOrderID, @TargetProductID, @Qty, @UPrice, 0.00);
    
    SET @ItemCounter = @ItemCounter + 1;
END;

SET IDENTITY_INSERT Sales.OrderItems OFF;
GO

-- Recompute order subtotals and totals based on items to ensure absolute math consistency
PRINT 'Updating Sales.Orders to match exact aggregated line totals...';
UPDATE Sales.Orders
SET 
    SubTotal = COALESCE((SELECT SUM(Quantity * UnitPrice) FROM Sales.OrderItems WHERE Sales.OrderItems.OrderID = Sales.Orders.OrderID), 0.00),
    TaxAmount = COALESCE((SELECT SUM(Quantity * UnitPrice) FROM Sales.OrderItems WHERE Sales.OrderItems.OrderID = Sales.Orders.OrderID), 0.00) * 0.08;
GO

-- Correct associated success payments value sums to align with recalculated order balances
UPDATE Sales.Payments
SET AmountPaid = (SELECT (SubTotal + TaxAmount + 10.00) FROM Sales.Orders WHERE Sales.Orders.OrderID = Sales.Payments.OrderID);
GO

-- ----------------------------------------------------------------------------
-- 11. SEEDING SALES.REVIEWS (Customer Feedback Reviews)
-- ----------------------------------------------------------------------------
PRINT 'Seeding Sales.Reviews...';
SET IDENTITY_INSERT Sales.Reviews ON;

INSERT INTO Sales.Reviews (ReviewID, CustomerID, ProductID, Rating, Comment, ReviewDate) VALUES
(1, 1, 1, 5, 'Absolutely love these headphones! Best noise cancellation ever.', '2026-04-22 12:00:00'),
(2, 2, 12, 4, 'Very convenient, coffee tastes great, but pods are a bit expensive.', '2026-04-23 15:30:00'),
(3, 3, 17, 5, 'Cooks everything perfectly. Highly recommend this brand!', '2026-04-24 18:00:00'),
(4, 4, 53, 5, 'Fun board game. Great for family nights.', '2026-04-25 10:20:00'),
(5, 5, 19, 4, 'Great suction, battery could last a bit longer on Max mode.', '2026-04-26 14:15:00');

SET IDENTITY_INSERT Sales.Reviews OFF;
GO

-- ----------------------------------------------------------------------------
-- 12. SEEDING AUDIT.AUDITLOGS (Activity Tracing Logs)
-- ----------------------------------------------------------------------------
PRINT 'Seeding Audit.AuditLogs...';
SET IDENTITY_INSERT Audit.AuditLogs ON;

INSERT INTO Audit.AuditLogs (LogID, LogSeverity, UserID, ActionPerformed, AffectedTable, AffectedRecordID, LogMessage, LoggedAt) VALUES
(1, 'INFO', 50, 'SEED_ROLES', 'Security.Roles', NULL, 'Database security application access roles seeded successfully.', '2026-06-02 01:00:00'),
(2, 'INFO', 50, 'SEED_USERS', 'Security.Users', NULL, '50 operational system users successfully imported.', '2026-06-02 01:00:10'),
(3, 'INFO', 50, 'SEED_PRODUCTS', 'Catalog.Products', NULL, '100 catalog product entries inserted with string check validation.', '2026-06-02 01:00:20'),
(4, 'INFO', 50, 'SEED_INVENTORY', 'Catalog.Inventory', NULL, 'Inventory stock locations successfully linked 1:1 to products.', '2026-06-02 01:00:30'),
(5, 'INFO', 50, 'SEED_ORDERS', 'Sales.Orders', NULL, '200 transaction orders populated with calculated taxes and flat shipping rates.', '2026-06-02 01:00:45'),
(6, 'INFO', 50, 'SEED_PAYMENTS', 'Sales.Payments', NULL, 'Payments mapped successfully with gate keys and references.', '2026-06-02 01:01:00');

SET IDENTITY_INSERT Audit.AuditLogs OFF;
GO

PRINT 'Data seeding complete!';
GO
