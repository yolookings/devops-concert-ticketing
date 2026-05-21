# ==========================================
# STAGE 1: Build Environment
# ==========================================
FROM node:20-alpine AS builder

# Set working directory
WORKDIR /app

# Copy package configurations
COPY package*.json ./

# Install packages with strict dependency locking
RUN npm ci

# Copy source code and config files
COPY . .

# Run production compilation
RUN npm run build

# ==========================================
# STAGE 2: Production Web Server
# ==========================================
FROM nginx:1.25-alpine

# Remove default server configurations
RUN rm -rf /etc/nginx/conf.d/*

# Copy custom high-security nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy production assets from compile stage
COPY --from=builder /app/dist /usr/share/nginx/html

# Expose HTTP port
EXPOSE 80

# Run Nginx in foreground
CMD ["nginx", "-g", "daemon off;"]
