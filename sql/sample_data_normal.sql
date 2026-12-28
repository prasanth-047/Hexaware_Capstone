USE MatchArenaDB;
GO

-- ============================================
-- dbo.Player  (PlayerID is IDENTITY: 1..15)
-- ============================================
INSERT INTO dbo.Player (Username, Region, SkillRating, Status) VALUES
(N'Alpha01',  N'NA', 1200, N'Online'),
(N'Alpha02',  N'EU',  950, N'Offline'),
(N'Alpha03',  N'AS', 1400, N'InMatch'),
(N'Alpha04',  N'NA',  800, N'Away'),
(N'Alpha05',  N'EU', 1600, N'Online'),
(N'Alpha06',  N'AS', 1100, N'Offline'),
(N'Alpha07',  N'NA', 1300, N'Online'),
(N'Alpha08',  N'EU',  700, N'Away'),
(N'Alpha09',  N'AS', 1000, N'Online'),
(N'Alpha10',  N'NA', 1550, N'InMatch'),
(N'Alpha11',  N'EU',  900, N'Offline'),
(N'Alpha12',  N'AS', 1250, N'Online'),
(N'Alpha13',  N'NA', 1050, N'Away'),
(N'Alpha14',  N'EU', 1350, N'Online'),
(N'Alpha15',  N'AS', 1150, N'Offline');
GO

-- ============================================
-- dbo.MatchmakingQueue (PlayerID 1..8)
-- ============================================
INSERT INTO dbo.MatchmakingQueue (PlayerID, Region, SkillRating, JoinedAt, Status) VALUES
(1, N'NA', 1200, CAST('2026-12-20T08:00:00' AS DATETIME2(6)), N'Waiting'),
(2, N'EU',  950, CAST('2026-12-20T08:01:00' AS DATETIME2(6)), N'Waiting'),
(3, N'AS', 1400, CAST('2026-12-20T08:02:00' AS DATETIME2(6)), N'Matched'),
(4, N'NA',  800, CAST('2026-12-20T08:03:00' AS DATETIME2(6)), N'Cancelled'),
(5, N'EU', 1600, CAST('2026-12-20T08:04:00' AS DATETIME2(6)), N'Waiting'),
(6, N'AS', 1100, CAST('2026-12-20T08:05:00' AS DATETIME2(6)), N'Matched'),
(7, N'NA', 1300, CAST('2026-12-20T08:06:00' AS DATETIME2(6)), N'Waiting'),
(8, N'EU',  700, CAST('2026-12-20T08:07:00' AS DATETIME2(6)), N'Cancelled');
GO

-- ============================================
-- dbo.Matche
-- ============================================
INSERT INTO dbo.Matche (Region, FormedAt, Status) VALUES
(N'NA', CAST('2026-12-20T09:00:00' AS DATETIME2(6)), N'InProgress'),
(N'EU', CAST('2026-12-20T09:10:00' AS DATETIME2(6)), N'Completed'),
(N'AS', CAST('2026-12-20T09:20:00' AS DATETIME2(6)), N'Completed'),
(N'NA', CAST('2026-12-20T09:30:00' AS DATETIME2(6)), N'InProgress'),
(N'EU', CAST('2026-12-20T09:40:00' AS DATETIME2(6)), N'Cancelled'),
(N'AS', CAST('2026-12-20T09:50:00' AS DATETIME2(6)), N'Completed');
GO

-- ============================================
-- dbo.MatchParticipant  (MatchID 1..6, PlayerID 1..15)
-- ============================================
INSERT INTO dbo.MatchParticipant (MatchID, PlayerID, Team) VALUES
-- Match 1 (NA, InProgress)
(1, 1, 1), (1, 2, 1), (1, 3, 2), (1, 4, 2),
-- Match 2 (EU, Completed)
(2, 5, 1), (2, 6, 1), (2, 7, 2), (2, 8, 2),
-- Match 3 (AS, Completed)
(3, 9, 1), (3, 10, 1), (3, 11, 2), (3, 12, 2),
-- Match 4 (NA, InProgress)
(4, 13, 1), (4, 14, 1), (4, 15, 2), (4, 1, 2),
-- Match 5 (EU, Cancelled)
(5, 2, 1), (5, 3, 1), (5, 4, 2), (5, 5, 2),
-- Match 6 (AS, Completed)
(6, 6, 1), (6, 7, 1), (6, 8, 2), (6, 9, 2);
GO

-- ============================================
-- dbo.MatchResult  (only Completed matches: 2, 3, 6)
-- ============================================
INSERT INTO dbo.MatchResult (MatchID, WinningTeam, RecordedAt) VALUES
(2, 1, CAST('2026-12-20T09:25:00' AS DATETIME2(6))),
(3, 2, CAST('2026-12-20T09:35:00' AS DATETIME2(6))),
(6, 1, CAST('2026-12-20T10:05:00' AS DATETIME2(6)));
GO

-- ============================================
-- dbo.LeaderboardEntry  (PlayerID 1..15)
-- ============================================
INSERT INTO dbo.LeaderboardEntry (PlayerID, SkillRating, UpdatedAt) VALUES
(1, 1200, CAST('2026-12-20T10:45:00' AS DATETIME2(6))),
(2,  950, CAST('2026-12-20T10:45:01' AS DATETIME2(6))),
(3, 1400, CAST('2026-12-20T10:45:02' AS DATETIME2(6))),
(4,  800, CAST('2026-12-20T10:45:03' AS DATETIME2(6))),
(5, 1600, CAST('2026-12-20T10:45:04' AS DATETIME2(6))),
(6, 1100, CAST('2026-12-20T10:45:05' AS DATETIME2(6))),
(7, 1300, CAST('2026-12-20T10:45:06' AS DATETIME2(6))),
(8,  700, CAST('2026-12-20T10:45:07' AS DATETIME2(6))),
(9, 1000, CAST('2026-12-20T10:45:08' AS DATETIME2(6))),
(10, 1550, CAST('2026-12-20T10:45:09' AS DATETIME2(6))),
(11,  900, CAST('2026-12-20T10:45:10' AS DATETIME2(6))),
(12, 1250, CAST('2026-12-20T10:45:11' AS DATETIME2(6))),
(13, 1050, CAST('2026-12-20T10:45:12' AS DATETIME2(6))),
(14, 1350, CAST('2026-12-20T10:45:13' AS DATETIME2(6))),
(15, 1150, CAST('2026-12-20T10:45:14' AS DATETIME2(6)));
GO

SELECT 'Normal sample data loaded successfully.' AS Info;
GO
