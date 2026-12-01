# ==========================================
# Stage 1: Build the React + Vite Application
# ==========================================
FROM node:20-alpine AS builder

WORKDIR /app

# Copy dependency manifests first to leverage Docker layer caching
COPY package*.json ./

# Install exact dependencies
RUN npm ci

# Copy the rest of the application files
COPY . .

# Build the production-ready static files into /app/dist
RUN npm run build

# ==========================================
# Stage 2: Serve the Static Files with Nginx
# ==========================================
FROM nginx:alpine

# Copy custom Nginx configuration (handles SPA client-side routing)
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy compiled static assets from the builder stage
COPY --from=builder /app/dist /usr/share/nginx/html

# Expose HTTP port 80
EXPOSE 80

# Start Nginx in the foreground
CMD ["nginx", "-g", "daemon off;"]
