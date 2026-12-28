USE MatchArenaDB;

SELECT '=== All Tables in MatchArenaDB ===' AS Info;
SHOW TABLES;

SELECT '=== Player Table Structure ===' AS Info;
DESCRIBE Player;

SELECT '=== MatchmakingQueue Table Structure ===' AS Info;
DESCRIBE MatchmakingQueue;

SELECT '=== Matche Table Structure ===' AS Info;
DESCRIBE Matche;

SELECT '=== MatchParticipant Table Structure ===' AS Info;
DESCRIBE MatchParticipant;

SELECT '=== MatchResult Table Structure ===' AS Info;
DESCRIBE MatchResult;

SELECT '=== LeaderboardEntry Table Structure ===' AS Info;
DESCRIBE LeaderboardEntry;

SELECT '=== Indexes on Player ===' AS Info;
SHOW INDEX FROM Player;

SELECT '=== Indexes on MatchmakingQueue ===' AS Info;
SHOW INDEX FROM MatchmakingQueue;

SELECT '=== Indexes on Matche ===' AS Info;
SHOW INDEX FROM Matche;

SELECT '=== Indexes on MatchParticipant ===' AS Info;
SHOW INDEX FROM MatchParticipant;

SELECT '=== Indexes on MatchResult ===' AS Info;
SHOW INDEX FROM MatchResult;

SELECT '=== Indexes on LeaderboardEntry ===' AS Info;
SHOW INDEX FROM LeaderboardEntry;

SELECT '=== Record Counts ===' AS Info;
SELECT 'Player'           AS TableName, COUNT(*) AS RecordCount FROM Player
UNION ALL
SELECT 'MatchmakingQueue', COUNT(*) FROM MatchmakingQueue
UNION ALL
SELECT 'Matche',          COUNT(*) FROM Matche
UNION ALL
SELECT 'MatchParticipant',COUNT(*) FROM MatchParticipant
UNION ALL
SELECT 'MatchResult',     COUNT(*) FROM MatchResult
UNION ALL
SELECT 'LeaderboardEntry',COUNT(*) FROM LeaderboardEntry;

SELECT '=== Minimum Record Count Verification ===' AS Info;

SELECT 'Player'              AS TableName,
       COUNT(*)              AS ActualCount,
       10                    AS MinimumRequired,
       CASE WHEN COUNT(*) >= 10 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM Player
UNION ALL
SELECT 'MatchmakingQueue', COUNT(*), 20,
       CASE WHEN COUNT(*) >= 20 THEN 'PASS' ELSE 'FAIL' END
FROM MatchmakingQueue
UNION ALL
SELECT 'Matche',           COUNT(*), 20,
       CASE WHEN COUNT(*) >= 20 THEN 'PASS' ELSE 'FAIL' END
FROM Matche
UNION ALL
SELECT 'MatchParticipant', COUNT(*), 200,
       CASE WHEN COUNT(*) >= 200 THEN 'PASS' ELSE 'FAIL' END
FROM MatchParticipant
UNION ALL
SELECT 'MatchResult',      COUNT(*), 20,
       CASE WHEN COUNT(*) >= 20 THEN 'PASS' ELSE 'FAIL' END
FROM MatchResult
UNION ALL
SELECT 'LeaderboardEntry', COUNT(*), 50,
       CASE WHEN COUNT(*) >= 50 THEN 'PASS' ELSE 'FAIL' END
FROM LeaderboardEntry;
