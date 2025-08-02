# Multi-stage Dockerfile for Next.js frontend and FastAPI backend

# Stage 1: Build Next.js frontend
FROM node:20-alpine AS frontend-deps
RUN apk add --no-cache libc6-compat python3 make g++
WORKDIR /app
COPY package.json package-lock.json* ./
RUN npm ci

FROM node:20-alpine AS frontend-builder
RUN apk add --no-cache libc6-compat python3 make g++
WORKDIR /app
COPY --from=frontend-deps /app/node_modules ./node_modules
COPY . .
# Only copy frontend files
COPY app ./app
COPY components ./components
COPY lib ./lib
COPY public ./public
COPY *.json *.js *.ts *.mjs ./
RUN npm run build

# Stage 2: Python backend setup
FROM python:3.11-slim AS backend-base
WORKDIR /app/api
RUN pip install poetry
COPY api/pyproject.toml api/poetry.lock* ./
RUN poetry config virtualenvs.create false && \
    poetry install  --no-interaction --no-ansi

# Stage 3: Final runtime image
FROM python:3.11-slim AS runner
WORKDIR /app

# Install Node.js for Next.js
RUN apt-get update && apt-get install -y \
    curl \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Copy Python dependencies
COPY --from=backend-base /usr/local/lib/python3.11/site-packages /usr/local/lib/python3.11/site-packages
COPY --from=backend-base /usr/local/bin /usr/local/bin

# Copy Next.js build
COPY --from=frontend-builder /app/.next/standalone ./
COPY --from=frontend-builder /app/.next/static ./.next/static
COPY --from=frontend-builder /app/public ./public

# Copy FastAPI backend
COPY api ./api

# Create startup script
RUN echo '#!/bin/bash\n\
# Start FastAPI backend in background (localhost only for internal access)\n\
cd /app/api && uvicorn main:app --host 127.0.0.1 --port 8000 &\n\
\n\
# Start Next.js frontend\n\
cd /app && node server.js' > /app/start.sh && \
    chmod +x /app/start.sh

# Set environment variables
ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV PORT=3000
ENV HOSTNAME="0.0.0.0"

# Expose ports
EXPOSE 3000 

# Start both services
CMD ["/app/start.sh"]