'use strict';

const fs = require('node:fs');
const path = require('node:path');
const { Pool } = require('pg');

async function main() {
  if (!process.env.DATABASE_URL) {
    throw new Error('DATABASE_URL is required before database migrations can run.');
  }

  const pool = new Pool({
    connectionString: process.env.DATABASE_URL,
    ssl: process.env.DB_SSL === 'true' ? { rejectUnauthorized: true } : false,
    max: 1,
    connectionTimeoutMillis: 10000,
  });

  const client = await pool.connect();
  try {
    await client.query('SELECT pg_advisory_lock(hashtext($1))', ['mealgo-schema-migrations']);
    await client.query(`
      CREATE TABLE IF NOT EXISTS mealgo_schema_migrations (
        migration_name text PRIMARY KEY,
        applied_at timestamptz NOT NULL DEFAULT now()
      )
    `);

    const dir = path.join(__dirname, 'database', 'migrations');
    const files = fs.readdirSync(dir)
      .filter((name) => /^\\d{3}_.+\\.sql$/.test(name))
      .sort();

    if (files.length !== 9) {
      throw new Error(`Expected 9 versioned SQL migrations, found ${files.length}.`);
    }

    for (const file of files) {
      const alreadyApplied = await client.query(
        'SELECT 1 FROM mealgo_schema_migrations WHERE migration_name = $1',
        [file],
      );
      if (alreadyApplied.rowCount > 0) {
        continue;
      }

      const sql = fs.readFileSync(path.join(dir, file), 'utf8');
      await client.query('BEGIN');
      try {
        await client.query(sql);
        await client.query(
          'INSERT INTO mealgo_schema_migrations (migration_name) VALUES ($1)',
          [file],
        );
        await client.query('COMMIT');
        console.log(`Applied database migration: ${file}`);
      } catch (error) {
        await client.query('ROLLBACK');
        throw new Error(`Migration ${file} failed: ${error.message}`);
      }
    }

    console.log('Database migrations are up to date.');
  } finally {
    try {
      await client.query('SELECT pg_advisory_unlock(hashtext($1))', ['mealgo-schema-migrations']);
    } catch {
      // The connection may already be broken; closing the pool releases the lock.
    }
    client.release();
    await pool.end();
  }
}

main().catch((error) => {
  console.error('MealGo database migration failed:', error.message);
  process.exitCode = 1;
});
