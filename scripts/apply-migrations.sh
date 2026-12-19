#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ ! -f .env ]]; then
  echo "Missing .env. Copy .env.example to .env and set strong secrets first." >&2
  exit 1
fi

docker compose up -d postgres
for migration in database/migrations/[0-9][0-9][0-9]_*.sql; do
  [[ -f "$migration" ]] || continue
  echo "Applying $migration"
  docker compose exec -T postgres psql -v ON_ERROR_STOP=1 -U mealgo -d mealgo < "$migration"
done

echo "All checked-in migrations have been applied."
