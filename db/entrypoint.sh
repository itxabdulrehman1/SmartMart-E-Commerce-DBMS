#!/bin/bash

# Start the helper process to initialize database in the background
/usr/src/app/db-init.sh &

# Call the default mssql entrypoint to start SQL Server in the foreground
exec /opt/mssql/bin/sqlservr
