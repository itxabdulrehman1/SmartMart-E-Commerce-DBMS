FROM node:20-alpine

WORKDIR /usr/src/app

# Copy dependency manifests
COPY package*.json ./

# Install frontend dependencies
RUN npm install

# Copy frontend source files
COPY . .

# Expose Vite dev server port
EXPOSE 3000

# Start Vite dev server in non-interactive container mode
CMD ["npm", "run", "dev"]
