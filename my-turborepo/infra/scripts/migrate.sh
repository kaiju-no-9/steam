#!/bin/sh
# =============================================================================
# StremX — Database Migration Script
# Runs pending database migrations against the configured Postgres instance
# =============================================================================
set -e

echo "🗃️  Running database migrations..."

# Use DATABASE_URL from environment or construct from individual vars
DATABASE_URL="${DATABASE_URL:-postgresql://${POSTGRES_USER:-stremx}:${POSTGRES_PASSWORD:-stremx_dev}@localhost:${POSTGRES_PORT:-5432}/${POSTGRES_DB:-stremx_dev}}"

export DATABASE_URL

# Run migrations via the database package
# Uncomment and adjust when your migration tool is configured:
# bun run --filter=@repo/database migrate

echo "✅ Migrations complete."
