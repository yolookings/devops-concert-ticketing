# ==========================================
# STAGE 1: Build Environment
# ==========================================
FROM node:20-alpine AS builder

# Set directory
WORKDIR /usr/src/app

# Copy dependency definition
COPY package*.json ./

# Install development dependencies to allow building or linting if needed
RUN npm ci

# Copy application files
COPY . .

# ==========================================
# STAGE 2: Security-Hardened Runner Environment
# ==========================================
FROM node:20-alpine

# Set environment production flag
ENV NODE_ENV=production
ENV PORT=3000

# Set running directory
WORKDIR /usr/src/app

# Copy only production dependencies to save space and reduce vulnerabilities
COPY package*.json ./
RUN npm ci --only=production

# Copy application source code
COPY --from=builder /usr/src/app/server.js ./server.js

# Hardening: Create a non-privileged system user & group
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Assign ownership of the working directory to the non-privileged user
RUN chown -R appuser:appgroup /usr/src/app

# Shift context to the non-privileged user
USER appuser

# Expose API PORT
EXPOSE 3000

# Run API Server
CMD ["node", "server.js"]
