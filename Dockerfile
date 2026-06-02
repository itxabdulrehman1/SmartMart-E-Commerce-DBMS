FROM node:20-alpine

WORKDIR /usr/src/app

# Copy dependency manifests
COPY package*.json ./

# Install production dependencies
RUN npm ci --only=production

# Copy application files (excluding those in .dockerignore)
COPY . .

# Remove client files from backend image to keep it lightweight
RUN rm -rf client

# Expose backend API port
EXPOSE 5000

# Start Express server
CMD ["npm", "start"]
