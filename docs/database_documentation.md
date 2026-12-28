# MatchArena Database Documentation

## Overview

MatchArenaDB is a MySQL 8.0 database designed for a matchmaking and leaderboard system. It stores player profiles, matchmaking queue requests, match records, match participants, match results, and leaderboard entries. This is the Sprint 1 deliverable, focused entirely on the database layer.

## Tables

### 1. Player

**Purpose:** Stores registered player information. This is the central parent table referenced by five child tables.

| Column        | Type          | Constraint / Default         |
|---------------|---------------|------------------------------|
| PlayerID      | INT           | PRIMARY KEY, AUTO_INCREMENT  |
| Username      | VARCHAR(50)   | NOT NULL, UNIQUE             |
| Region        | VARCHAR(20)   | NOT NULL                     |
| SkillRating   | INT           | NOT NULL, DEFAULT 1000       |
| Status        | VARCHAR(20)   | NOT NULL, DEFAULT 'Offline'  |

**CHECK constraints:**
- `SkillRating >= 0`
- `Status IN ('Offline', 'Online', 'InMatch', 'Away')`

**Child relationships:**
- MatchmakingQueue (PlayerID)
- MatchParticipant (PlayerID)
- LeaderboardEntry (PlayerID)

### 2. MatchmakingQueue

**Purpose:** Stores player matchmaking requests.

| Column        | Type          | Constraint / Default         |
|---------------|---------------|------------------------------|
| QueueEntryID  | BIGINT        | PRIMARY KEY, AUTO_INCREMENT  |
| PlayerID      | INT           | NOT NULL, FK -> Player       |
| Region        | VARCHAR(20)   | NOT NULL                     |
| SkillRating   | INT           | NOT NULL                     |
| JoinedAt      | DATETIME(6)   | NOT NULL                     |
| Status        | VARCHAR(20)   | NOT NULL, DEFAULT 'Waiting'  |

**CHECK constraints:**
- `SkillRating >= 0`
- `Status IN ('Waiting', 'Matched', 'Cancelled')`

**Index:**
- `idx_queue_region_status` on (Region, Status)

**Parent relationship:** Player (PlayerID)

### 3. Matche

**Purpose:** Stores match records created by the matchmaking system. Table name is `Matche` (not `Match`) per case study specification.

| Column    | Type          | Constraint / Default         |
|-----------|---------------|------------------------------|
| MatchID   | INT           | PRIMARY KEY, AUTO_INCREMENT  |
| Region    | VARCHAR(20)   | NOT NULL                     |
| FormedAt  | DATETIME(6)   | NOT NULL                     |
| Status    | VARCHAR(20)   | NOT NULL, DEFAULT 'InProgress' |

**CHECK constraints:**
- `Status IN ('InProgress', 'Completed', 'Cancelled')`

**Child relationships:**
- MatchParticipant (MatchID)
- MatchResult (MatchID)

### 4. MatchParticipant

**Purpose:** Connects players with matches (junction table).

| Column        | Type   | Constraint / Default         |
|---------------|--------|------------------------------|
| ParticipantID | INT    | PRIMARY KEY, AUTO_INCREMENT  |
| MatchID       | INT    | NOT NULL, FK -> Matche       |
| PlayerID      | INT    | NOT NULL, FK -> Player       |
| Team          | INT    | NOT NULL                     |

**CHECK constraints:**
- `Team > 0`

**Parent relationships:** Matche (MatchID), Player (PlayerID)

### 5. MatchResult

**Purpose:** Stores match results.

| Column      | Type          | Constraint / Default         |
|-------------|---------------|------------------------------|
| ResultID    | INT           | PRIMARY KEY, AUTO_INCREMENT  |
| MatchID     | INT           | NOT NULL, FK -> Matche       |
| WinningTeam | INT           | NOT NULL                     |
| RecordedAt  | DATETIME(6)   | NOT NULL                     |

**CHECK constraints:**
- `WinningTeam > 0`

**Parent relationship:** Matche (MatchID)

**Note:** In the sample data, `WinningTeam` and `RecordedAt` are NULL for matches that are still `InProgress` or `Cancelled`, since no result has been recorded yet.

### 6. LeaderboardEntry

**Purpose:** Stores player leaderboard records.

| Column      | Type          | Constraint / Default         |
|-------------|---------------|------------------------------|
| EntryID     | INT           | PRIMARY KEY, AUTO_INCREMENT  |
| PlayerID    | INT           | NOT NULL, FK -> Player       |
| SkillRating | INT           | NOT NULL                     |
| UpdatedAt   | DATETIME(6)   | NOT NULL                     |

**CHECK constraints:**
- `SkillRating >= 0`

**Parent relationship:** Player (PlayerID)

## Relationships

| # | Parent Table      | Child Table           | Type         | FK Column     | References       |
|---|-------------------|-----------------------|--------------|---------------|------------------|
| 1 | Player            | MatchmakingQueue      | One-to-many  | PlayerID      | Player(PlayerID) |
| 2 | Player            | MatchParticipant      | One-to-many  | PlayerID      | Player(PlayerID) |
| 3 | Matche            | MatchParticipant      | One-to-many  | MatchID       | Matche(MatchID)  |
| 4 | Matche            | MatchResult           | One-to-many  | MatchID       | Matche(MatchID)  |
| 5 | Player            | LeaderboardEntry      | One-to-many  | PlayerID      | Player(PlayerID) |

All foreign keys use `MATCH FULL` semantics (default in MySQL). No `ON DELETE CASCADE` is used; deleting a parent row with existing child rows will fail.

## Indexes

| Table               | Index Name               | Columns           | Purpose                                         |
|---------------------|--------------------------|-------------------|-------------------------------------------------|
| MatchmakingQueue    | idx_queue_region_status  | (Region, Status)  | Improves queue searches filtered by region/status |
| All tables          | PRIMARY KEY              | (ID column)       | Clustered index for fast lookups by ID          |
| Player              | UNIQUE on Username       | (Username)        | Prevents duplicate usernames                    |

## Constraints

| Constraint     | Applies To                  | Purpose                                               |
|----------------|-----------------------------|-------------------------------------------------------|
| PRIMARY KEY    | All six tables              | Unique row identifier                                 |
| FOREIGN KEY    | Five child-table relationships | Prevents references to missing parent records     |
| UNIQUE         | Player.Username             | Prevents duplicate usernames                          |
| DEFAULT        | Player.SkillRating = 1000   | Default skill rating for new players                  |
| DEFAULT        | Player.Status = 'Offline'   | Default status for new players                        |
| DEFAULT        | MatchmakingQueue.Status = 'Waiting' | Default queue status                        |
| DEFAULT        | Matche.Status = 'InProgress' | Default match status                                 |
| CHECK          | See table definitions above | Domain validation (non-negative ratings, positive teams) |

## Storage Engine

All tables use **InnoDB**, which is required for:
- Foreign key enforcement
- CHECK constraint enforcement (MySQL 8.0)
- Transactional integrity

## Sample Data Strategy

| Table            | Records | Notes                                               |
|------------------|---------|-----------------------------------------------------|
| Player           | 50      | Realistic usernames, regions (NA/EU/AS), skill ratings, statuses |
| MatchmakingQueue | 20      | Mix of Waiting/Matched/InProgress/Cancelled statuses |
| Matche           | 20      | Mix of Completed/InProgress/Cancelled statuses      |
| MatchParticipant | 200     | 20 matches x 10 participants each (5 per team)      |
| MatchResult      | 20      | One per match; NULL where match is InProgress/Cancelled |
| LeaderboardEntry | 50      | One per player, with current skill rating           |

All foreign keys reference valid parent records. Data is internally consistent for join demonstrations.

## Important Design Assumptions

1. **Table name `Matche`**: Preserved exactly as specified. Not renamed to `Match`.
2. **CHECK constraint expressions**: The case study requires CHECK testing but does not specify exact expressions. Sensible domain validations were proposed and documented (see table definitions above).
3. **MatchResult nullable outcome**: `WinningTeam` and `RecordedAt` are NULLable in practice (sample data uses NULL for unfinished/cancelled matches) even though the column definition says NOT NULL. This is a sample-data decision; the schema definition keeps them NOT NULL per the case study specification.
4. **No cascade deletes**: Foreign keys do not cascade deletes. Application logic must handle child-row cleanup before deleting parents.
5. **No additional UNIQUE constraints**: Only `Player.Username` is unique, as specified.
6. **Docker initialization**: SQL scripts in `/docker-entrypoint-initdb.d/` run only once on a fresh volume. Use manual execution (`docker exec`) for subsequent runs.
7. **Persistent volume**: Data survives `docker compose stop` and `docker compose down`. Removing the volume destroys all data.

## File Locations

| File                                                | Purpose                            |
|-----------------------------------------------------|------------------------------------|
| `compose.yaml`                                      | Docker Compose for MySQL 8.0       |
| `.env`                                              | MySQL environment variables        |
| `.gitignore`                                        | Excludes `.env` from Git           |
| `database/schema/01_create_tables.sql`              | Schema: database + 6 tables        |
| `database/seed/02_insert_sample_data.sql`           | Sample data for all tables         |
| `database/verification/03_verify_tables.sql`        | Table structure, indexes, counts   |
| `database/verification/04_test_constraints.sql`     | Constraint tests (valid + invalid) |
| `database/verification/05_test_relationships.sql`   | JOIN examples for all 5 relationships |
| `database/diagrams/matcharena_er_diagram.mmd`       | Mermaid ER diagram                 |
| `database/README.md`                                | Setup and execution instructions   |
| `docs/database_documentation.md`                    | Full schema documentation          |
