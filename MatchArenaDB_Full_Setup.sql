IF DB_ID(N'MatchArenaDB') IS NULL
    CREATE DATABASE MatchArenaDB COLLATE Latin1_General_100_CI_AI_SC;
GO

USE MatchArenaDB;
GO

DROP TABLE IF EXISTS dbo.MatchResult;
DROP TABLE IF EXISTS dbo.MatchParticipant;
DROP TABLE IF EXISTS dbo.LeaderboardEntry;
DROP TABLE IF EXISTS dbo.MatchmakingQueue;
DROP TABLE IF EXISTS dbo.Matche;
DROP TABLE IF EXISTS dbo.Player;
GO

CREATE TABLE dbo.Player (
    PlayerID     INT IDENTITY(1,1) NOT NULL,
    Username     NVARCHAR(50) NOT NULL,
    Region       NVARCHAR(20) NOT NULL,
    SkillRating  INT NOT NULL CONSTRAINT df_player_skillrating DEFAULT 1000,
    Status       NVARCHAR(20) NOT NULL CONSTRAINT df_player_status DEFAULT N'Offline',

    CONSTRAINT pk_player PRIMARY KEY (PlayerID),
    CONSTRAINT uq_player_username UNIQUE (Username),
    CONSTRAINT chk_player_skillrating CHECK (SkillRating >= 0),
    CONSTRAINT chk_player_status
        CHECK (Status IN (N'Offline', N'Online', N'InMatch', N'Away'))
);

CREATE TABLE dbo.MatchmakingQueue (
    QueueEntryID BIGINT IDENTITY(1,1) NOT NULL,
    PlayerID     INT NOT NULL,
    Region       NVARCHAR(20) NOT NULL,
    SkillRating  INT NOT NULL,
    JoinedAt     DATETIME2(6) NOT NULL,
    Status       NVARCHAR(20) NOT NULL CONSTRAINT df_queue_status DEFAULT N'Waiting',

    CONSTRAINT pk_matchmakingqueue PRIMARY KEY (QueueEntryID),
    CONSTRAINT fk_queue_player
        FOREIGN KEY (PlayerID) REFERENCES dbo.Player(PlayerID),
    CONSTRAINT chk_queue_skillrating CHECK (SkillRating >= 0),
    CONSTRAINT chk_queue_status
        CHECK (Status IN (N'Waiting', N'Matched', N'Cancelled')),

    INDEX idx_queue_region_status (Region, Status)
);

CREATE TABLE dbo.Matche (
    MatchID   INT IDENTITY(1,1) NOT NULL,
    Region    NVARCHAR(20) NOT NULL,
    FormedAt  DATETIME2(6) NOT NULL,
    Status    NVARCHAR(20) NOT NULL CONSTRAINT df_matche_status DEFAULT N'InProgress',

    CONSTRAINT pk_matche PRIMARY KEY (MatchID),
    CONSTRAINT chk_matche_status
        CHECK (Status IN (N'InProgress', N'Completed', N'Cancelled'))
);

CREATE TABLE dbo.MatchParticipant (
    ParticipantID INT IDENTITY(1,1) NOT NULL,
    MatchID       INT NOT NULL,
    PlayerID      INT NOT NULL,
    Team          INT NOT NULL,

    CONSTRAINT pk_matchparticipant PRIMARY KEY (ParticipantID),
    CONSTRAINT fk_participant_matche
        FOREIGN KEY (MatchID) REFERENCES dbo.Matche(MatchID),
    CONSTRAINT fk_participant_player
        FOREIGN KEY (PlayerID) REFERENCES dbo.Player(PlayerID),
    CONSTRAINT chk_participant_team CHECK (Team > 0)
);

CREATE TABLE dbo.MatchResult (
    ResultID     INT IDENTITY(1,1) NOT NULL,
    MatchID      INT NOT NULL,
    WinningTeam  INT NOT NULL,
    RecordedAt   DATETIME2(6) NOT NULL,

    CONSTRAINT pk_matchresult PRIMARY KEY (ResultID),
    CONSTRAINT fk_result_matche
        FOREIGN KEY (MatchID) REFERENCES dbo.Matche(MatchID),
    CONSTRAINT chk_result_winningteam CHECK (WinningTeam > 0)
);

CREATE TABLE dbo.LeaderboardEntry (
    EntryID      INT IDENTITY(1,1) NOT NULL,
    PlayerID     INT NOT NULL,
    SkillRating  INT NOT NULL,
    UpdatedAt    DATETIME2(6) NOT NULL,

    CONSTRAINT pk_leaderboardentry PRIMARY KEY (EntryID),
    CONSTRAINT fk_leaderboard_player
        FOREIGN KEY (PlayerID) REFERENCES dbo.Player(PlayerID),
    CONSTRAINT chk_leaderboard_skillrating CHECK (SkillRating >= 0)
);
GO

WITH player_numbers AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM player_numbers WHERE n < 50
)
INSERT INTO dbo.Player (Username, Region, SkillRating, Status)
SELECT
    CONCAT(N'Player', RIGHT(CONCAT('0', n), 2)),
    CASE (n - 1) % 3
        WHEN 0 THEN N'NA'
        WHEN 1 THEN N'EU'
        ELSE N'AS'
    END,
    900 + (n * 17) % 600,
    CASE n % 4
        WHEN 0 THEN N'Offline'
        WHEN 1 THEN N'Online'
        WHEN 2 THEN N'Away'
        ELSE N'InMatch'
    END
FROM player_numbers
ORDER BY n;

INSERT INTO dbo.MatchmakingQueue
    (PlayerID, Region, SkillRating, JoinedAt, Status)
SELECT
    PlayerID,
    Region,
    SkillRating,
    DATEADD(SECOND, PlayerID, CAST('2026-12-20T08:00:00' AS DATETIME2(6))),
    CASE PlayerID % 3
        WHEN 0 THEN N'Matched'
        WHEN 1 THEN N'Waiting'
        ELSE N'Cancelled'
    END
FROM dbo.Player
WHERE PlayerID <= 20
ORDER BY PlayerID;

WITH match_numbers AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM match_numbers WHERE n < 20
)
INSERT INTO dbo.Matche (Region, FormedAt, Status)
SELECT
    CASE (n - 1) % 3
        WHEN 0 THEN N'NA'
        WHEN 1 THEN N'EU'
        ELSE N'AS'
    END,
    DATEADD(MINUTE, n * 5, CAST('2026-12-20T09:00:00' AS DATETIME2(6))),
    CASE
        WHEN n IN (1, 2, 3, 6, 8, 9, 11, 13, 15, 16, 19) THEN N'Completed'
        WHEN n IN (17, 20) THEN N'Cancelled'
        ELSE N'InProgress'
    END
FROM match_numbers
ORDER BY n;

WITH match_numbers AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM match_numbers WHERE n < 20
),
slot_numbers AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM slot_numbers WHERE n < 10
)
INSERT INTO dbo.MatchParticipant (MatchID, PlayerID, Team)
SELECT
    m.n,
    ((m.n - 1) * 10 + (s.n - 1)) % 50 + 1,
    CASE WHEN s.n <= 5 THEN 1 ELSE 2 END
FROM match_numbers AS m
CROSS JOIN slot_numbers AS s
ORDER BY m.n, s.n;

INSERT INTO dbo.MatchResult (MatchID, WinningTeam, RecordedAt)
SELECT
    MatchID,
    CASE WHEN MatchID % 2 = 0 THEN 2 ELSE 1 END,
    DATEADD(MINUTE, 12, FormedAt)
FROM dbo.Matche
WHERE Status = N'Completed'
ORDER BY MatchID;

INSERT INTO dbo.LeaderboardEntry (PlayerID, SkillRating, UpdatedAt)
SELECT
    PlayerID,
    SkillRating,
    DATEADD(SECOND, PlayerID, CAST('2026-12-20T10:45:00' AS DATETIME2(6)))
FROM dbo.Player
ORDER BY PlayerID;
GO

SELECT 'TABLE LIST' AS Verification;
SELECT name AS TableName FROM sys.tables ORDER BY name;

SELECT 'PLAYER STRUCTURE' AS Verification;
EXEC sp_columns @table_name = N'Player', @table_owner = N'dbo';

SELECT 'MATCHMAKINGQUEUE STRUCTURE' AS Verification;
EXEC sp_columns @table_name = N'MatchmakingQueue', @table_owner = N'dbo';

SELECT 'MATCHE STRUCTURE' AS Verification;
EXEC sp_columns @table_name = N'Matche', @table_owner = N'dbo';

SELECT 'MATCHPARTICIPANT STRUCTURE' AS Verification;
EXEC sp_columns @table_name = N'MatchParticipant', @table_owner = N'dbo';

SELECT 'MATCHRESULT STRUCTURE' AS Verification;
EXEC sp_columns @table_name = N'MatchResult', @table_owner = N'dbo';

SELECT 'LEADERBOARDENTRY STRUCTURE' AS Verification;
EXEC sp_columns @table_name = N'LeaderboardEntry', @table_owner = N'dbo';

SELECT 'MATCHMAKINGQUEUE INDEXES' AS Verification;
EXEC sp_helpindex N'dbo.MatchmakingQueue';

SELECT 'RECORD COUNTS' AS Verification;

SELECT 'Player' AS TableName, COUNT(*) AS RecordCount FROM dbo.Player
UNION ALL
SELECT 'MatchmakingQueue', COUNT(*) FROM dbo.MatchmakingQueue
UNION ALL
SELECT 'Matche', COUNT(*) FROM dbo.Matche
UNION ALL
SELECT 'MatchParticipant', COUNT(*) FROM dbo.MatchParticipant
UNION ALL
SELECT 'MatchResult', COUNT(*) FROM dbo.MatchResult
UNION ALL
SELECT 'LeaderboardEntry', COUNT(*) FROM dbo.LeaderboardEntry;

SELECT 'MINIMUM RECORD REQUIREMENTS' AS Verification;

SELECT 'Player' AS TableName, COUNT(*) AS ActualCount,
       10 AS MinimumRequired,
       IIF(COUNT(*) >= 10, 'PASS', 'FAIL') AS TestStatus
FROM dbo.Player
UNION ALL
SELECT 'MatchmakingQueue', COUNT(*), 10, IIF(COUNT(*) >= 10, 'PASS', 'FAIL')
FROM dbo.MatchmakingQueue
UNION ALL
SELECT 'Matche', COUNT(*), 10, IIF(COUNT(*) >= 10, 'PASS', 'FAIL')
FROM dbo.Matche
UNION ALL
SELECT 'MatchParticipant', COUNT(*), 200, IIF(COUNT(*) >= 200, 'PASS', 'FAIL')
FROM dbo.MatchParticipant
UNION ALL
SELECT 'MatchResult', COUNT(*), 10, IIF(COUNT(*) >= 10, 'PASS', 'FAIL')
FROM dbo.MatchResult
UNION ALL
SELECT 'LeaderboardEntry', COUNT(*), 10, IIF(COUNT(*) >= 10, 'PASS', 'FAIL')
FROM dbo.LeaderboardEntry;

SELECT 'FOREIGN KEY ORPHAN CHECKS (all values should be zero)' AS Verification;

SELECT
    (SELECT COUNT(*)
     FROM dbo.MatchmakingQueue q
     LEFT JOIN dbo.Player p ON p.PlayerID = q.PlayerID
     WHERE p.PlayerID IS NULL) AS QueueOrphanPlayers,

    (SELECT COUNT(*)
     FROM dbo.MatchParticipant mp
     LEFT JOIN dbo.Player p ON p.PlayerID = mp.PlayerID
     WHERE p.PlayerID IS NULL) AS ParticipantOrphanPlayers,

    (SELECT COUNT(*)
     FROM dbo.MatchParticipant mp
     LEFT JOIN dbo.Matche m ON m.MatchID = mp.MatchID
     WHERE m.MatchID IS NULL) AS ParticipantOrphanMatches,

    (SELECT COUNT(*)
     FROM dbo.MatchResult r
     LEFT JOIN dbo.Matche m ON m.MatchID = r.MatchID
     WHERE m.MatchID IS NULL) AS ResultOrphanMatches,

    (SELECT COUNT(*)
     FROM dbo.LeaderboardEntry le
     LEFT JOIN dbo.Player p ON p.PlayerID = le.PlayerID
     WHERE p.PlayerID IS NULL) AS LeaderboardOrphanPlayers;
GO

BEGIN TRANSACTION;
INSERT INTO dbo.Player (Username, Region)
VALUES (N'DefaultTestPlayer', N'NA');
SELECT PlayerID, Username, SkillRating, Status
FROM dbo.Player
WHERE Username = N'DefaultTestPlayer';
ROLLBACK TRANSACTION;

BEGIN TRANSACTION;
INSERT INTO dbo.MatchmakingQueue (PlayerID, Region, SkillRating, JoinedAt)
VALUES (1, N'NA', 1000, SYSDATETIME());
SELECT TOP (1) QueueEntryID, PlayerID, Status
FROM dbo.MatchmakingQueue
WHERE PlayerID = 1
ORDER BY QueueEntryID DESC;
ROLLBACK TRANSACTION;

BEGIN TRANSACTION;
INSERT INTO dbo.Matche (Region, FormedAt)
VALUES (N'NA', SYSDATETIME());
SELECT TOP (1) MatchID, Region, Status
FROM dbo.Matche
ORDER BY MatchID DESC;
ROLLBACK TRANSACTION;
GO

SELECT
    p.PlayerID, p.Username,
    q.QueueEntryID, q.Region AS QueueRegion,
    q.SkillRating AS QueueSkillRating, q.Status AS QueueStatus
FROM dbo.Player p
INNER JOIN dbo.MatchmakingQueue q ON q.PlayerID = p.PlayerID
ORDER BY p.PlayerID;

SELECT
    p.PlayerID, p.Username,
    mp.ParticipantID, mp.MatchID, mp.Team
FROM dbo.Player p
INNER JOIN dbo.MatchParticipant mp ON mp.PlayerID = p.PlayerID
ORDER BY mp.MatchID, mp.ParticipantID;

SELECT
    m.MatchID, m.Region, m.Status AS MatchStatus,
    mp.ParticipantID, mp.PlayerID, mp.Team
FROM dbo.Matche m
INNER JOIN dbo.MatchParticipant mp ON mp.MatchID = m.MatchID
ORDER BY m.MatchID, mp.ParticipantID;

SELECT
    m.MatchID, m.Region, m.Status AS MatchStatus,
    r.ResultID, r.WinningTeam, r.RecordedAt
FROM dbo.Matche m
LEFT JOIN dbo.MatchResult r ON r.MatchID = m.MatchID
ORDER BY m.MatchID;

SELECT
    p.PlayerID, p.Username,
    le.EntryID, le.SkillRating AS LeaderboardRating, le.UpdatedAt
FROM dbo.Player p
INNER JOIN dbo.LeaderboardEntry le ON le.PlayerID = p.PlayerID
ORDER BY le.SkillRating DESC;
GO
