# ============================================================================
# API Service Dockerfile
# Lightweight Alpine Node image for the Express/Hono API server
# ============================================================================
FROM node:22-alpine AS base

RUN apk add --no-cache libc6-compat
RUN corepack enable && corepack prepare bun@1.3.10 --activate
RUN bun add -g turbo@^2.9.14

# --- Prune stage ---
FROM base AS pruner
WORKDIR /app
COPY . .
RUN turbo prune --scope=api --docker

# --- Install & Build stage ---
FROM base AS installer
WORKDIR /app

COPY --from=pruner /app/out/json/ .
COPY --from=pruner /app/out/bun.lock ./bun.lock
RUN bun install --frozen-lockfile

COPY --from=pruner /app/out/full/ .
RUN turbo run build --filter=api

# --- Production Runner ---
FROM node:22-alpine AS runner

RUN apk add --no-cache libc6-compat dumb-init
RUN corepack enable && corepack prepare bun@1.3.10 --activate

WORKDIR /app

RUN addgroup --system --gid 1001 stremx && \
    adduser --system --uid 1001 stremx

COPY --from=installer --chown=stremx:stremx /app .

USER stremx

EXPOSE 4000

ENTRYPOINT ["dumb-init", "--"]
CMD ["bun", "run", "--filter=api", "start"]
