#!/bin/sh
# =============================================================================
# StremX — Database Seed Script
# Populates the database with sample data for development
# =============================================================================
set -e

echo "🌱 Seeding database..."

# Use DATABASE_URL from environment or construct from individual vars
DATABASE_URL="${DATABASE_URL:-postgresql://${POSTGRES_USER:-stremx}:${POSTGRES_PASSWORD:-stremx_dev}@localhost:${POSTGRES_PORT:-5432}/${POSTGRES_DB:-stremx_dev}}"

export DATABASE_URL

# Run seed via the database package
# Uncomment and adjust when your seed script is configured:
# bun run --filter=@repo/database seed

echo "✅ Seeding complete."
