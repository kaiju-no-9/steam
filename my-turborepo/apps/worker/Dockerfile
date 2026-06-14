# ============================================================================
# Worker Service Dockerfile
# Alpine Node image for background workers (transcode, packaging, etc.)
# Includes ffmpeg for media processing
# ============================================================================
FROM node:22-alpine AS base

RUN apk add --no-cache libc6-compat
RUN corepack enable && corepack prepare bun@1.3.10 --activate
RUN bun add -g turbo@^2.9.14

# --- Prune stage ---
FROM base AS pruner
WORKDIR /app
COPY . .
RUN turbo prune --scope=worker --docker

# --- Install & Build stage ---
FROM base AS installer
WORKDIR /app

COPY --from=pruner /app/out/json/ .
COPY --from=pruner /app/out/bun.lock ./bun.lock
RUN bun install --frozen-lockfile

COPY --from=pruner /app/out/full/ .
RUN turbo run build --filter=worker

# --- Production Runner ---
FROM node:22-alpine AS runner

# ffmpeg is essential for the worker's transcoding/packaging tasks
RUN apk add --no-cache libc6-compat dumb-init ffmpeg
RUN corepack enable && corepack prepare bun@1.3.10 --activate

WORKDIR /app

RUN addgroup --system --gid 1001 stremx && \
    adduser --system --uid 1001 stremx

# Create media directories the worker will use
RUN mkdir -p /app/data/uploads /app/data/transcoded /app/data/hls && \
    chown -R stremx:stremx /app/data

COPY --from=installer --chown=stremx:stremx /app .

USER stremx

ENTRYPOINT ["dumb-init", "--"]
CMD ["bun", "run", "--filter=worker", "start"]
