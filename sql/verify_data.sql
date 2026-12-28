USE MatchArenaDB;
GO

/* ============================================================
   1. GOOD DATA - RECORD COUNTS
   ============================================================ */
SELECT 'GOOD DATA - RECORD COUNTS' AS Section;

SELECT 'Player' AS TableName, COUNT(*) AS RecordCount FROM dbo.Player
UNION ALL SELECT 'MatchmakingQueue', COUNT(*) FROM dbo.MatchmakingQueue
UNION ALL SELECT 'Matche', COUNT(*) FROM dbo.Matche
UNION ALL SELECT 'MatchParticipant', COUNT(*) FROM dbo.MatchParticipant
UNION ALL SELECT 'MatchResult', COUNT(*) FROM dbo.MatchResult
UNION ALL SELECT 'LeaderboardEntry', COUNT(*) FROM dbo.LeaderboardEntry;
GO

/* ============================================================
   2. GOOD DATA - CONSTRAINT / INTEGRITY CHECKS (expect all zeros)
   ============================================================ */
SELECT 'GOOD DATA - INTEGRITY CHECKS' AS Section;

-- Orphan foreign keys (should all be 0)
SELECT
    (SELECT COUNT(*) FROM dbo.MatchmakingQueue q
     LEFT JOIN dbo.Player p ON p.PlayerID = q.PlayerID
     WHERE p.PlayerID IS NULL) AS QueueOrphanPlayers,

    (SELECT COUNT(*) FROM dbo.MatchParticipant mp
     LEFT JOIN dbo.Player p ON p.PlayerID = mp.PlayerID
     WHERE p.PlayerID IS NULL) AS ParticipantOrphanPlayers,

    (SELECT COUNT(*) FROM dbo.MatchParticipant mp
     LEFT JOIN dbo.Matche m ON m.MatchID = mp.MatchID
     WHERE m.MatchID IS NULL) AS ParticipantOrphanMatches,

    (SELECT COUNT(*) FROM dbo.MatchResult r
     LEFT JOIN dbo.Matche m ON m.MatchID = r.MatchID
     WHERE m.MatchID IS NULL) AS ResultOrphanMatches,

    (SELECT COUNT(*) FROM dbo.LeaderboardEntry le
     LEFT JOIN dbo.Player p ON p.PlayerID = le.PlayerID
     WHERE p.PlayerID IS NULL) AS LeaderboardOrphanPlayers;

-- Invalid domain values (should all be 0)
SELECT
    (SELECT COUNT(*) FROM dbo.Player
     WHERE SkillRating < 0
        OR Status NOT IN (N'Offline', N'Online', N'InMatch', N'Away')) AS InvalidPlayerRows,

    (SELECT COUNT(*) FROM dbo.MatchmakingQueue
     WHERE SkillRating < 0
        OR Status NOT IN (N'Waiting', N'Matched', N'Cancelled')) AS InvalidQueueRows,

    (SELECT COUNT(*) FROM dbo.Matche
     WHERE Status NOT IN (N'InProgress', N'Completed', N'Cancelled')) AS InvalidMatchRows,

    (SELECT COUNT(*) FROM dbo.MatchParticipant WHERE Team <= 0) AS InvalidParticipantTeams,

    (SELECT COUNT(*) FROM dbo.MatchResult WHERE WinningTeam <= 0) AS InvalidResultTeams,

    (SELECT COUNT(*) FROM dbo.LeaderboardEntry WHERE SkillRating < 0) AS InvalidLeaderboardRows;

-- Duplicate usernames (should return no rows)
SELECT Username, COUNT(*) AS DuplicateCount
FROM dbo.Player
GROUP BY Username
HAVING COUNT(*) > 1;
GO

/* ============================================================
   3. GOOD DATA - VALID INSERTS (each rolled back, nothing persists)
   ============================================================ */
SELECT 'GOOD DATA - VALID INSERTS (rolled back)' AS Section;

BEGIN TRANSACTION;
INSERT INTO dbo.Player (Username, Region, SkillRating, Status)
VALUES (N'GoodPlayer01', N'EU', 1500, N'Online');
SELECT PlayerID, Username, Region, SkillRating, Status
FROM dbo.Player WHERE Username = N'GoodPlayer01';
ROLLBACK TRANSACTION;
GO

BEGIN TRANSACTION;
INSERT INTO dbo.MatchmakingQueue (PlayerID, Region, SkillRating, JoinedAt, Status)
VALUES (1, N'NA', 1200, SYSDATETIME(), N'Waiting');
SELECT TOP (1) QueueEntryID, PlayerID, Status
FROM dbo.MatchmakingQueue WHERE PlayerID = 1 ORDER BY QueueEntryID DESC;
ROLLBACK TRANSACTION;
GO

BEGIN TRANSACTION;
INSERT INTO dbo.Matche (Region, FormedAt, Status)
VALUES (N'AS', SYSDATETIME(), N'InProgress');
SELECT TOP (1) MatchID, Region, Status FROM dbo.Matche ORDER BY MatchID DESC;
ROLLBACK TRANSACTION;
GO

BEGIN TRANSACTION;
INSERT INTO dbo.MatchResult (MatchID, WinningTeam, RecordedAt)
VALUES (2, 2, DATEADD(MINUTE, 15, (SELECT FormedAt FROM dbo.Matche WHERE MatchID = 2)));
SELECT ResultID, MatchID, WinningTeam, RecordedAt
FROM dbo.MatchResult WHERE MatchID = 2 AND WinningTeam = 2;
ROLLBACK TRANSACTION;
GO

BEGIN TRANSACTION;
INSERT INTO dbo.MatchParticipant (MatchID, PlayerID, Team)
VALUES (1, 5, 1);
SELECT ParticipantID, MatchID, PlayerID, Team
FROM dbo.MatchParticipant WHERE MatchID = 1 AND PlayerID = 5;
ROLLBACK TRANSACTION;
GO

BEGIN TRANSACTION;
INSERT INTO dbo.LeaderboardEntry (PlayerID, SkillRating, UpdatedAt)
VALUES (1, 1200, SYSDATETIME());
SELECT EntryID, PlayerID, SkillRating
FROM dbo.LeaderboardEntry WHERE PlayerID = 1 ORDER BY EntryID DESC;
ROLLBACK TRANSACTION;
GO

/* ============================================================
   4. BAD DATA - INVALID INSERTS (each should be rejected)
   ============================================================ */
SELECT 'BAD DATA - INVALID INSERTS (each should fail)' AS Section;

-- BAD-01: Duplicate username (UNIQUE constraint uq_player_username)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.Player (Username, Region) VALUES (N'Alpha01', N'NA');
    COMMIT TRANSACTION;
    SELECT 'BAD-01 Duplicate username' AS Test, 'UNEXPECTEDLY PASSED' AS Result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'BAD-01 Duplicate username' AS Test, 'CORRECTLY REJECTED' AS Result, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

-- BAD-02: NULL in NOT NULL column (Username)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.Player (Username, Region, SkillRating, Status)
    VALUES (NULL, N'NA', 1000, N'Online');
    COMMIT TRANSACTION;
    SELECT 'BAD-02 NULL username' AS Test, 'UNEXPECTEDLY PASSED' AS Result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'BAD-02 NULL username' AS Test, 'CORRECTLY REJECTED' AS Result, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

-- BAD-03: Negative SkillRating on Player (CHECK chk_player_skillrating)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.Player (Username, Region, SkillRating, Status)
    VALUES (N'BadPlayer03', N'NA', -50, N'Online');
    COMMIT TRANSACTION;
    SELECT 'BAD-03 Negative skill rating (Player)' AS Test, 'UNEXPECTEDLY PASSED' AS Result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'BAD-03 Negative skill rating (Player)' AS Test, 'CORRECTLY REJECTED' AS Result, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

-- BAD-04: Invalid Status on Player (CHECK chk_player_status)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.Player (Username, Region, SkillRating, Status)
    VALUES (N'BadPlayer04', N'NA', 1000, N'Hacking');
    COMMIT TRANSACTION;
    SELECT 'BAD-04 Invalid status (Player)' AS Test, 'UNEXPECTEDLY PASSED' AS Result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'BAD-04 Invalid status (Player)' AS Test, 'CORRECTLY REJECTED' AS Result, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

-- BAD-05: Orphan PlayerID in MatchmakingQueue (FOREIGN KEY fk_queue_player)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.MatchmakingQueue (PlayerID, Region, SkillRating, JoinedAt, Status)
    VALUES (999999, N'NA', 1000, SYSDATETIME(), N'Waiting');
    COMMIT TRANSACTION;
    SELECT 'BAD-05 Orphan PlayerID (Queue)' AS Test, 'UNEXPECTEDLY PASSED' AS Result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'BAD-05 Orphan PlayerID (Queue)' AS Test, 'CORRECTLY REJECTED' AS Result, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

-- BAD-06: Team <= 0 in MatchParticipant (CHECK chk_participant_team)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.MatchParticipant (MatchID, PlayerID, Team) VALUES (1, 1, 0);
    COMMIT TRANSACTION;
    SELECT 'BAD-06 Team <= 0 (Participant)' AS Test, 'UNEXPECTEDLY PASSED' AS Result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'BAD-06 Team <= 0 (Participant)' AS Test, 'CORRECTLY REJECTED' AS Result, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

-- BAD-07: Negative SkillRating in LeaderboardEntry (CHECK chk_leaderboard_skillrating)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.LeaderboardEntry (PlayerID, SkillRating, UpdatedAt)
    VALUES (1, -100, SYSDATETIME());
    COMMIT TRANSACTION;
    SELECT 'BAD-07 Negative skill rating (Leaderboard)' AS Test, 'UNEXPECTEDLY PASSED' AS Result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'BAD-07 Negative skill rating (Leaderboard)' AS Test, 'CORRECTLY REJECTED' AS Result, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

-- BAD-08: Invalid status in MatchmakingQueue (CHECK chk_queue_status)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.MatchmakingQueue (PlayerID, Region, SkillRating, JoinedAt, Status)
    VALUES (1, N'NA', 1000, SYSDATETIME(), N'Playing');
    COMMIT TRANSACTION;
    SELECT 'BAD-08 Invalid status (Queue)' AS Test, 'UNEXPECTEDLY PASSED' AS Result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'BAD-08 Invalid status (Queue)' AS Test, 'CORRECTLY REJECTED' AS Result, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

-- BAD-09: WinningTeam <= 0 in MatchResult (CHECK chk_result_winningteam)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.MatchResult (MatchID, WinningTeam, RecordedAt)
    VALUES (2, -1, SYSDATETIME());
    COMMIT TRANSACTION;
    SELECT 'BAD-09 WinningTeam <= 0 (Result)' AS Test, 'UNEXPECTEDLY PASSED' AS Result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'BAD-09 WinningTeam <= 0 (Result)' AS Test, 'CORRECTLY REJECTED' AS Result, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

-- BAD-10: Orphan MatchID in MatchResult (FOREIGN KEY fk_result_matche)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.MatchResult (MatchID, WinningTeam, RecordedAt)
    VALUES (999999, 1, SYSDATETIME());
    COMMIT TRANSACTION;
    SELECT 'BAD-10 Orphan MatchID (Result)' AS Test, 'UNEXPECTEDLY PASSED' AS Result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT 'BAD-10 Orphan MatchID (Result)' AS Test, 'CORRECTLY REJECTED' AS Result, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

SELECT 'Verification complete.' AS Info;
GO
