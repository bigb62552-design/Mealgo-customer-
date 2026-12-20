#!/bin/sh
set -eu

: "${DATABASE_URL:?DATABASE_URL is required}"

psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -c '
  CREATE TABLE IF NOT EXISTS mealgo_schema_migrations (
    name text PRIMARY KEY,
    applied_at timestamptz NOT NULL DEFAULT now()
  );
'

found=0
for migration in /migrations/[0-9][0-9][0-9]_*.sql; do
  [ -f "$migration" ] || continue
  found=1
  name=$(basename "$migration")
  applied=$(psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -Atqc \
    "SELECT 1 FROM mealgo_schema_migrations WHERE name = '$name'")

  if [ "$applied" = "1" ]; then
    echo "Skipping already applied migration: $name"
    continue
  fi

  echo "Applying migration: $name"
  psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -1 \
    -v migration_name="$name" \
    -f "$migration" \
    -c "INSERT INTO mealgo_schema_migrations(name) VALUES (:'migration_name');"
done

if [ "$found" -ne 1 ]; then
  echo "No numbered SQL migrations found in /migrations."
  exit 1
fi

echo "Database migrations are up to date."
