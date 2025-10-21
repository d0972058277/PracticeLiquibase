# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Liquibase-based database version control project for PostgreSQL. The project manages database migrations through SQL changesets and supports automated deployment via CI/CD pipelines on GitHub Actions, GitLab CI, and Azure DevOps.

## Architecture

### Core Components

**master.xml** - The root changelog file that automatically includes all SQL files from `changes/` directory in alphabetical order. This is why all SQL files must use numeric prefixes (001, 002, 003...).

**changes/** - SQL migration files following the naming convention `{序號}-{描述}.sql`. Each file must start with:
```sql
-- liquibase formatted sql
-- changeset author:changeset-id
```

**liquibase.properties** - Local development configuration pointing to Docker container (`postgres:5432`).

**liquibase.docker.properties** - CI/CD configuration using environment variables for database connection.

### Execution Flow

1. Liquibase reads `master.xml`
2. `<includeAll path="changes/"/>` directive scans the `changes/` directory
3. SQL files are executed in alphabetical order (hence the numeric prefix requirement)
4. Each changeset is tracked in `DATABASECHANGELOG` table to prevent re-execution

## Common Commands

### Local Development (Docker)

```bash
# Start PostgreSQL
docker-compose up -d postgres

# Wait for database to be ready
timeout 30 sh -c 'until docker exec porridge-postgres pg_isready -U postgres; do sleep 1; done'

# Run migrations
docker-compose run --rm liquibase --defaults-file=liquibase.properties update

# Check pending migrations
docker-compose run --rm liquibase --defaults-file=liquibase.properties status

# Preview SQL without executing
docker-compose run --rm liquibase --defaults-file=liquibase.properties update-sql

# View migration history
docker-compose run --rm liquibase --defaults-file=liquibase.properties history

# Rollback last N changes
docker-compose run --rm liquibase --defaults-file=liquibase.properties rollback-count 1

# Clean up
docker-compose down
```

### Testing Database Reset

```bash
# Drop and recreate schema (for dev only)
docker exec porridge-postgres psql -U postgres -d porridge_dev -c "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"

# Re-run all migrations
docker-compose run --rm liquibase --defaults-file=liquibase.properties update
```

## Creating New Migrations

### File Naming Convention
- Format: `{序號}-{描述}.sql` (e.g., `006-add-user-avatar.sql`)
- 序號 must be zero-padded (001, 002, 003) to ensure correct alphabetical ordering
- 描述 should be lowercase English with hyphens

### Required SQL Format

Every SQL file MUST start with these two lines:
```sql
-- liquibase formatted sql
-- changeset author:changeset-id
```

For complex operations requiring multiple changesets in one file, use the pattern shown in `changes/004-create-categories.sql`:
```sql
-- liquibase formatted sql

-- changeset author:1
CREATE TABLE ...

-- changeset author:2
ALTER TABLE ...
```

### Special Considerations

**Functions and Triggers**: When using PostgreSQL dollar-quoted strings (`$$`), use `splitStatements:false` to prevent parsing issues. See `changes/005-create-update-trigger.sql` for reference.

**Concurrent Operations**: For operations that cannot run in transactions (e.g., `CREATE INDEX CONCURRENTLY`), add:
```sql
-- runInTransaction:false
```

**Rollback**: Always provide rollback statements:
```sql
-- rollback DROP TABLE table_name;
```

## CI/CD Architecture

The project implements a two-stage CI/CD pattern:

**CI Stage (Pull Requests)** - Validation only, no database changes:
- `validate` - Checks changelog format
- `status` - Lists pending migrations
- `update-sql` - Previews SQL to be executed

**CD Stage (Push to main/develop)** - Actual deployment:
- `update` - Executes migrations
- `status` - Confirms execution
- `history` - Shows migration log

All three platforms (GitHub/GitLab/Azure) require these environment variables:
- `DB_URL` - JDBC connection string
- `DB_USERNAME` - Database user
- `DB_PASSWORD` - Database password (store as Secret)

## Important Constraints

1. **Never modify executed changesets** - Liquibase tracks changesets by their checksum. Modifying an already-executed changeset will cause validation errors. Always create a new migration file to fix issues.

2. **File ordering is critical** - Since `master.xml` uses `<includeAll>`, migrations execute in alphabetical order. The numeric prefix system (001, 002, 003) ensures proper sequencing.

3. **Database-specific features** - This project targets PostgreSQL. SQL syntax like `SERIAL`, `JSONB`, and PostgreSQL-specific functions are supported.

4. **UTF-8 encoding required** - All SQL files must be UTF-8 encoded without BOM.

## Documentation Structure

- **README.md** - Quick start guide and basic usage
- **SQL-FORMAT-GUIDE.md** - Comprehensive SQL format specification with advanced examples
- **CI-CD-SETUP.md** - Detailed CI/CD setup for all three platforms

When helping users, direct them to the appropriate guide based on their needs rather than duplicating information.
