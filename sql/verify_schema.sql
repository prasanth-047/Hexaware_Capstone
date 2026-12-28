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
