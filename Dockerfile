# ==============================================================================
# Base Stage
# ==============================================================================
FROM node:20-alpine AS base

WORKDIR /app

# Copy dependency definitions
COPY gpu-cluster-simulation/package*.json ./

# Install dependencies
RUN npm ci

# Copy the rest of the application code
COPY gpu-cluster-simulation/ ./

# Expose the default port
EXPOSE 3038

# ==============================================================================
# Development Stage
# ==============================================================================
FROM base AS development
ENV NODE_ENV=development
# Run the Vite development server with Hot Module Replacement (HMR)
CMD ["npx", "vite", "--host", "0.0.0.0", "--port", "3038"]

# ==============================================================================
# Production Stage
# ==============================================================================
FROM base AS production
ENV NODE_ENV=production
# Build the application at runtime to inject env variables, then serve via preview
CMD npm run build && npx vite preview --host 0.0.0.0 --port 3038
