# Use Node.js 18 as base image
FROM node:18-alpine AS base

# Install dependencies only when needed
FROM base AS deps
# Check https://github.com/nodejs/docker-node/tree/b4117f9333da4138b03a546ec926ef50a31506c3#nodealpine to understand why libc6-compat might be needed.
RUN apk add --no-cache libc6-compat

WORKDIR /app

# Install pnpm
RUN npm install -g pnpm

# Copy package files
COPY package.json pnpm-lock.yaml ./

# Install dependencies
RUN pnpm install --frozen-lockfile

# Rebuild the source code only when needed
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Install pnpm
RUN npm install -g pnpm

# Create a dummy .env.local file for build time
RUN echo "POSTGRES_URL=postgresql://dummy:dummy@dummy:5432/dummy" > .env.local
RUN echo "AUTH_SECRET=dummy-secret-for-build" >> .env.local
RUN echo "XAI_API_KEY=dummy-key" >> .env.local
RUN echo "REDIS_URL=redis://dummy:6379" >> .env.local

# Generate database types (this won't actually run migrations during build)
RUN pnpm db:generate

# Build the application
RUN pnpm build

# Production image, copy all the files and run next
FROM base AS runner
WORKDIR /app

ENV NODE_ENV production

RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

# Copy built application
COPY --from=builder /app/public ./public
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static

# Copy additional files needed for database operations
COPY --from=builder /app/lib ./lib
COPY --from=builder /app/drizzle.config.ts ./drizzle.config.ts
COPY --from=builder /app/package.json ./package.json

# Install only production dependencies and tsx for migrations
RUN npm install -g pnpm && pnpm install --prod --frozen-lockfile && pnpm add tsx

USER nextjs

EXPOSE 3000

ENV PORT 3000
ENV HOSTNAME "0.0.0.0"

# Create startup script that runs migrations and starts the app
CMD ["sh", "-c", "npx tsx lib/db/migrate.ts && node server.js"]