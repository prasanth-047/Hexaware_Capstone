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
