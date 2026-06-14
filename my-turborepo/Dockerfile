
FROM node:22-alpine AS base

# Install system dependencies needed across stages
RUN apk add --no-cache libc6-compat
RUN corepack enable && corepack prepare bun@1.3.10 --activate

# Install turbo globally
RUN bun add -g turbo@^2.9.14

# ============================================================================
# Pruner stage — Use `turbo prune` to create a minimal monorepo subset
# ============================================================================
FROM base AS pruner

WORKDIR /app
COPY . .

# The target app is passed as a build arg (e.g., "api", "worker", "web", "docs")
ARG APP_NAME
RUN turbo prune --scope=${APP_NAME} --docker

# ============================================================================
# Installer stage — Install dependencies for the pruned workspace
# ============================================================================
FROM base AS installer

WORKDIR /app

# Copy pruned lockfile and package.json manifests first (better layer caching)
COPY --from=pruner /app/out/json/ .
COPY --from=pruner /app/out/bun.lock ./bun.lock

# Install dependencies
RUN bun install --frozen-lockfile

# Copy pruned source code
COPY --from=pruner /app/out/full/ .

# Build the target app and its dependencies via turbo
ARG APP_NAME
RUN turbo run build --filter=${APP_NAME}

# ============================================================================
# Runner stage — Minimal production image
# ============================================================================
FROM node:22-alpine AS runner

RUN apk add --no-cache libc6-compat dumb-init
RUN corepack enable && corepack prepare bun@1.3.10 --activate

WORKDIR /app

# Don't run as root
RUN addgroup --system --gid 1001 stremx && \
    adduser --system --uid 1001 stremx

# Copy the built output from installer
COPY --from=installer --chown=stremx:stremx /app .

USER stremx

# Default — overridden per-service in docker-compose
CMD ["echo", "No CMD specified. Override in docker-compose.yml."]
