#!/bin/bash

# Define paths to check
SQLCMD_PATH="sqlcmd"
if [ -f "/opt/mssql-tools/bin/sqlcmd" ]; then
    SQLCMD_PATH="/opt/mssql-tools/bin/sqlcmd"
elif [ -f "/opt/mssql-tools18/bin/sqlcmd" ]; then
    SQLCMD_PATH="/opt/mssql-tools18/bin/sqlcmd"
fi

echo "Using sqlcmd path: $SQLCMD_PATH"

# Wait for SQL Server to start (up to 60 seconds)
echo "Waiting for SQL Server to start..."
for i in {1..60}; do
    # Try running simple query (checking with and without -C flag)
    $SQLCMD_PATH -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C -Q "SELECT 1" &> /dev/null
    STATUS_C=$?
    $SQLCMD_PATH -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -Q "SELECT 1" &> /dev/null
    STATUS_NO_C=$?
    
    if [ $STATUS_C -eq 0 ] || [ $STATUS_NO_C -eq 0 ]; then
        echo "SQL Server is ready."
        break
    fi
    echo "SQL Server not ready yet, sleeping 2 seconds..."
    sleep 2
done

# Wrapper function to execute SQL commands/files
execute_sql() {
    # Check if -C option works
    $SQLCMD_PATH -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C -Q "SELECT 1" &> /dev/null
    if [ $? -eq 0 ]; then
        $SQLCMD_PATH -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C "$@"
    else
        $SQLCMD_PATH -S localhost -U sa -P "$MSSQL_SA_PASSWORD" "$@"
    fi
}

echo "Initializing SmartMart database..."

# 1. Create database and login if they don't exist
execute_sql -Q "IF DB_ID('SmartMart') IS NULL CREATE DATABASE SmartMart;"
execute_sql -Q "IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'smartmart_user') CREATE LOGIN smartmart_user WITH PASSWORD = 'SmartMartPassword123!', DEFAULT_DATABASE = SmartMart, CHECK_POLICY = OFF;"
execute_sql -Q "USE SmartMart; IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'smartmart_user') BEGIN CREATE USER smartmart_user FOR LOGIN smartmart_user; ALTER ROLE db_owner ADD MEMBER smartmart_user; END;"

# 2. Run DDL, SPs, seeding scripts
echo "Running create_tables.sql..."
execute_sql -d SmartMart -i /usr/src/app/create_tables.sql

echo "Running create_cart_table.sql..."
execute_sql -d SmartMart -i /usr/src/app/create_cart_table.sql

echo "Running create_views.sql..."
execute_sql -d SmartMart -i /usr/src/app/create_views.sql

echo "Running user_defined_functions.sql..."
execute_sql -d SmartMart -i /usr/src/app/user_defined_functions.sql

echo "Running triggers.sql..."
execute_sql -d SmartMart -i /usr/src/app/triggers.sql

echo "Running stored_procedures.sql..."
execute_sql -d SmartMart -i /usr/src/app/stored_procedures.sql

echo "Running insert_data.sql..."
execute_sql -d SmartMart -i /usr/src/app/insert_data.sql

echo "Running security_roles.sql..."
execute_sql -d SmartMart -i /usr/src/app/security_roles.sql

echo "Running indexing_strategy.sql..."
execute_sql -d SmartMart -i /usr/src/app/indexing_strategy.sql

echo "SmartMart Database initialization complete!"
