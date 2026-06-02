FROM mcr.microsoft.com/mssql/server:2022-latest

USER root

# Create application directory
RUN mkdir -p /usr/src/app
WORKDIR /usr/src/app

# Copy SQL scripts into the container
COPY create_tables.sql /usr/src/app/
COPY create_cart_table.sql /usr/src/app/
COPY create_views.sql /usr/src/app/
COPY user_defined_functions.sql /usr/src/app/
COPY triggers.sql /usr/src/app/
COPY stored_procedures.sql /usr/src/app/
COPY insert_data.sql /usr/src/app/
COPY security_roles.sql /usr/src/app/
COPY indexing_strategy.sql /usr/src/app/

# Copy initialization script and entrypoint
COPY db/db-init.sh /usr/src/app/
COPY db/entrypoint.sh /usr/src/app/

# Make scripts executable
RUN chmod +x /usr/src/app/db-init.sh
RUN chmod +x /usr/src/app/entrypoint.sh

# Convert line endings of scripts to Unix style to prevent syntax errors
RUN sed -i 's/\r$//' /usr/src/app/db-init.sh
RUN sed -i 's/\r$//' /usr/src/app/entrypoint.sh

# Switch back to standard non-root mssql user
USER mssql

ENTRYPOINT ["/bin/bash", "/usr/src/app/entrypoint.sh"]
