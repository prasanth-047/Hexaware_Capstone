# MatchArena Database - README

This document explains how to set up, run, and verify the MatchArena database (Sprint 1 deliverable).

## Project Structure

```
MatchArena/
├── .env                          # MySQL environment variables (not committed to Git)
├── .gitignore                    # Git ignore rules
├── compose.yaml                  # Docker Compose configuration for MySQL 8.0
│
├── database/
│   ├── README.md                 # This file
│   ├── schema/
│   │   └── 01_create_tables.sql  # Creates MatchArenaDB and all six tables
│   ├── seed/
│   │   └── 02_insert_sample_data.sql  # Inserts sample data into all tables
│   ├── verification/
│   │   ├── 03_verify_tables.sql  # Verifies tables, indexes, and record counts
│   │   ├── 04_test_constraints.sql    # Tests UNIQUE, FK, CHECK, and DEFAULT constraints
│   │   └── 05_test_relationships.sql  # Verifies all five relationships with JOINs
│   └── diagrams/
│       └── matcharena_er_diagram.mmd  # Mermaid ER diagram
│
└── docs/
    └── database_documentation.md  # Full schema and design documentation
```

## Requirements

- Docker Desktop (Windows 11)
- MySQL 8.0 container
- Database name: `MatchArenaDB`
- MySQL port: `3306`

## How to Start MySQL

From PowerShell in the `MatchArena` project directory:

```powershell
docker compose up -d
```

This starts the `matcharena-mysql` container with:
- Image: `mysql:8.0`
- Port mapping: `3306:3306`
- Persistent volume: `matcharena_mysql_data`
- Restart policy: `unless-stopped`
- Environment variables loaded from `.env`

Check that the container is running:

```powershell
docker ps
```

You should see `matcharena-mysql` listed with status `Up` and ports `0.0.0.0:3306->3306/tcp`.

## How to Execute Each SQL Script

MySQL initialization scripts mounted into `/docker-entrypoint-initdb.d/` run **only once**, when the database data directory is initially empty. If the volume already contains data, you must apply scripts manually.

Use the MySQL root password from your `.env` file (default: `rootpassword123`).

### 1. Schema script (create database and tables)

```powershell
Get-Content .\database\schema\01_create_tables.sql |
docker exec -i matcharena-mysql mysql -u root -p MatchArenaDB
```

### 2. Sample data script

```powershell
Get-Content .\database\seed\02_insert_sample_data.sql |
docker exec -i matcharena-mysql mysql -u root -p MatchArenaDB
```

### 3. Verification scripts

```powershell
Get-Content .\database\verification\03_verify_tables.sql |
docker exec -i matcharena-mysql mysql -u root -p MatchArenaDB

Get-Content .\database\verification\04_test_constraints.sql |
docker exec -i matcharena-mysql mysql -u root -p MatchArenaDB

Get-Content .\database\verification\05_test_relationships.sql |
docker exec -i matcharena-mysql mysql -u root -p MatchArenaDB
```

## How to Connect Using the MySQL Command Line

Interactive session:

```powershell
docker exec -it matcharena-mysql mysql -u root -p
```

Then inside the MySQL prompt:

```sql
USE MatchArenaDB;
SHOW TABLES;
SELECT COUNT(*) FROM Player;
```

Exit with `exit;` or `Ctrl+D`.

## How to Verify the Database

Run the verification script (03) and check:

- Six tables exist: `Player`, `MatchmakingQueue`, `Matche`, `MatchParticipant`, `MatchResult`, `LeaderboardEntry`
- Every table has at least 10 records
- `MatchParticipant` has at least 200 records
- Index `idx_queue_region_status` exists on `MatchmakingQueue`
- All foreign keys are defined

Example verification queries:

```sql
SHOW TABLES;

SELECT COUNT(*) FROM Player;
SELECT COUNT(*) FROM MatchmakingQueue;
SELECT COUNT(*) FROM Matche;
SELECT COUNT(*) FROM MatchParticipant;
SELECT COUNT(*) FROM MatchResult;
SELECT COUNT(*) FROM LeaderboardEntry;

SHOW INDEX FROM MatchmakingQueue;
```

## How to Stop the Docker Container

```powershell
docker compose stop
```

Or stop and remove the container (keeps the persistent volume):

```powershell
docker compose down
```

## How to Preserve Database Data

Database data is stored in the named Docker volume `matcharena_mysql_data`. It persists across `docker compose stop` and `docker compose down` (unless you explicitly remove the volume). Do **not** delete the volume unless you want to lose all data.

## How to Reset the Database

### Option A: Reset data only (keep volume, recreate schema)

Stop the container, remove the volume contents, and restart:

```powershell
docker compose down
docker volume rm matcharena_mysql_data
docker compose up -d
```

**WARNING:** `docker volume rm matcharena_mysql_data` permanently deletes all database data. This cannot be undone. Only run this if you want a completely fresh database.

### Option B: Re-run scripts on existing database

If the schema already exists, re-running `01_create_tables.sql` is safe (it uses `CREATE ... IF NOT EXISTS`). Re-running `02_insert_sample_data.sql` will create duplicate records (except for `Player.Username` which is UNIQUE). To reset cleanly, use Option A.

## Assumptions and Deviations from the Case Study

The following implementation decisions were made and documented:

1. **Table name `Matche`**: Preserved exactly as specified in the case study (not `Match`).
2. **CHECK constraints**: The case study requires CHECK testing but does not specify exact expressions. The following were added:
   - `Player.SkillRating >= 0`
   - `Player.Status IN ('Offline', 'Online', 'InMatch', 'Away')`
   - `MatchmakingQueue.SkillRating >= 0`
   - `MatchmakingQueue.Status IN ('Waiting', 'Matched', 'Cancelled')`
   - `Matche.Status IN ('InProgress', 'Completed', 'Cancelled')`
   - `MatchParticipant.Team > 0`
   - `MatchResult.WinningTeam > 0`
   - `LeaderboardEntry.SkillRating >= 0`
3. **No cascade deletes**: Foreign keys do not use `ON DELETE CASCADE` unless explicitly justified.
4. **No additional UNIQUE constraints**: Only `Player.Username` has a UNIQUE constraint, as specified.
5. **MatchResult nullable fields**: `WinningTeam` and `RecordedAt` allow NULL for matches that are still `InProgress` or `Cancelled` (no result recorded yet).
6. **Sample data counts**: Player=50, MatchmakingQueue=20, Matche=20, MatchParticipant=200, MatchResult=20, LeaderboardEntry=50.
7. **Storage engine**: All tables use InnoDB (required for foreign keys and CHECK constraints in MySQL 8.0).
8. **Character set**: `utf8mb4` with `utf8mb4_0900_ai_ci` collation for full Unicode support.
