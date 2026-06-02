# SmartMart - Advanced E-Commerce DBMS System

SmartMart is a full-stack, enterprise-grade e-commerce application built to showcase advanced Database Management System (DBMS) principles using **Microsoft SQL Server**, **Express (Node.js)**, and **React (Vite)**.

It includes advanced features such as transaction-safe checkouts, transactional stock restoration on cancellations, indexing strategies, analytical reports, roles-based access control (RBAC), and custom stored procedures/functions.

---

## 🛠️ Technology Stack

- **Frontend**: React.js, Vite, Bootstrap 5, Vanilla CSS (harmonious Teal & Cream theme)
- **Backend**: Node.js, Express.js, Microsoft SQL Server driver (`mssql`)
- **Database**: Microsoft SQL Server (Transact-SQL)
- **Orchestration**: Docker & Docker Compose

---

## 🚀 Running the Project with Docker (Recommended)

Docker is the easiest way to get the project running. It spins up the SQL Server database, runs all the initialization DDL & seed data scripts automatically, and starts both the backend API and the React dev client.

### Prerequisites
- Install [Docker Desktop](https://www.docker.com/products/docker-desktop/) on your system.

### Startup
1. Open your terminal in the project root directory.
2. Run the following command:
   ```bash
   docker compose up --build
   ```
3. Once the build completes and the terminal shows "Database initialization complete!", access the application in your browser:
   - **Frontend**: [http://localhost:3000](http://localhost:3000)
   - **Backend API**: [http://localhost:5000](http://localhost:5000)
   - **SQL Server Port**: `1433` (accessible locally via credentials: user `smartmart_user` / password `SmartMartPassword123!`)

---

## 💻 Running the Project Manually (Local Setup)

If you prefer to run the application natively on your host machine without using Docker, follow these steps:

### Prerequisites
- Install **Node.js** (v18 or higher)
- Install **Microsoft SQL Server** (configured with SQL Server Authentication / Mixed Mode enabled)
- Install **SQL Server Management Studio (SSMS)** or a database terminal client.

### Step 1: Database Setup
1. Open SQL Server Management Studio and connect to your database instance.
2. Run a query to create the database:
   ```sql
   CREATE DATABASE SmartMart;
   ```
3. Run a query to create the application user and grant permissions:
   ```sql
   CREATE LOGIN smartmart_user WITH PASSWORD = 'SmartMartPassword123!', DEFAULT_DATABASE = SmartMart, CHECK_POLICY = OFF;
   USE SmartMart;
   CREATE USER smartmart_user FOR LOGIN smartmart_user;
   ALTER ROLE db_owner ADD MEMBER smartmart_user;
   ```
4. Connect to the `SmartMart` database context and execute the following initialization `.sql` scripts in order:
   1. `create_tables.sql`
   2. `create_cart_table.sql`
   3. `create_views.sql`
   4. `user_defined_functions.sql`
   5. `triggers.sql`
   6. `stored_procedures.sql`
   7. `insert_data.sql`
   8. `security_roles.sql`
   9. `indexing_strategy.sql`

### Step 2: Environment Setup
1. Copy the `.env.example` file in the root directory to a new file named `.env`:
   ```bash
   cp .env.example .env
   ```
2. Open `.env` and verify your local SQL Server credentials match:
   ```env
   DB_USER=smartmart_user
   DB_PASSWORD=SmartMartPassword123!
   DB_SERVER=localhost
   DB_DATABASE=SmartMart
   DB_PORT=1433
   ```

### Step 3: Run the Services
1. **Start the Backend API**:
   - Navigate to the root directory and install dependencies:
     ```bash
     npm install
     ```
   - Start the backend server:
     ```bash
     npm run dev
     ```
     *(The backend runs on [http://localhost:5000](http://localhost:5000))*

2. **Start the Frontend Client**:
   - Navigate to the `client` directory:
     ```bash
     cd client
     ```
   - Install dependencies:
     ```bash
     npm install
     ```
   - Start the Vite development client:
     ```bash
     npm run dev
     ```
     *(The frontend runs on [http://localhost:3000](http://localhost:3000))*

---

## 📂 Project Structure

- `db/` - Contains Docker-specific database initialization entrypoints and setup scripts.
- `client/` - Contains the React + Vite frontend application.
  - `src/components/` - Common UI elements (Navbar, Footer, Product Cards).
  - `src/pages/` - Application view pages (Shop Catalog, Checkout, Orders history, Admin Panel).
- `controllers/` - Express route controllers handling business logic boundaries.
- `services/` - Service layers handling transaction coordination.
- `repositories/` - Data Access Objects wrapping SQL query strings and database stored procedure bindings.
- `routes/` - Router mappings grouping endpoints.
- `config/` - Connection pools and authentication secrets.
- `*.sql` - All database DDL schema structures, analytical scripts, indexes, and sample seeds.

---

## 🔒 Default Login Credentials (Seeded Data)

For testing purposes, you can login to the frontend with the following seeded accounts:

| Email | Password | Role | Description |
| :--- | :--- | :--- | :--- |
| `itxarrehman@gmail.com` | `password123` | **Customer** | Default customer profile |
| `manager@smartmart.com` | `password123` | **Manager** | Full product & inventory catalog dashboard access |
| `dba@smartmart.com` | `password123` | **DBA** | Access to transactional audit logs & database metadata |
