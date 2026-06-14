#!/bin/sh
# =============================================================================
# StremX — Initial Setup Script
# Run this once to bootstrap the development environment
# =============================================================================
set -e

echo "🚀 StremX Setup"
echo "================"

# 1. Copy env files if they don't exist
if [ ! -f .env ]; then
  echo "📋 Creating .env from .env.example..."
  cp .env.example .env
  echo "   ⚠️  Edit .env with your settings before starting services."
fi

# 2. Install dependencies
echo "📦 Installing dependencies with bun..."
bun install

# 3. Build all packages
echo "🔨 Building packages..."
bun run build

# 4. Start infrastructure services
echo "🐳 Starting infrastructure (Postgres, Redis)..."
docker compose up -d postgres redis

# 5. Wait for services to be healthy
echo "⏳ Waiting for Postgres to be ready..."
until docker compose exec postgres pg_isready -U stremx > /dev/null 2>&1; do
  sleep 1
done
echo "   ✅ Postgres is ready."

echo "⏳ Waiting for Redis to be ready..."
until docker compose exec redis redis-cli ping > /dev/null 2>&1; do
  sleep 1
done
echo "   ✅ Redis is ready."

# 6. Run migrations
echo "🗃️  Running database migrations..."
sh infra/scripts/migrate.sh

echo ""
echo "✅ Setup complete!"
echo "   Run 'docker compose -f docker-compose.yml -f docker-compose.dev.yml up' to start all services."
echo "   Or run 'bun run dev' for local development without Docker."
