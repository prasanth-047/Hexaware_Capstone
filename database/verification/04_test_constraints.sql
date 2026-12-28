USE MatchArenaDB;

SELECT '========================================' AS '';
SELECT '  Constraint Tests (all rolled back)'   AS '';
SELECT '========================================' AS '';

SELECT 'TEST 1: Duplicate username rejection (UNIQUE on Player.Username)' AS '';

SELECT Username FROM Player WHERE Username = 'AlphaStriker';

START TRANSACTION;
INSERT INTO Player (Username, Region, SkillRating, Status)
VALUES ('AlphaStriker', 'NA', 1000, 'Online');
ROLLBACK;

SELECT '  Expected result: INSERT fails with duplicate key error.' AS '';
SELECT '  Username AlphaStriker remains unique in the table.'     AS '';
SELECT '' AS '';

SELECT 'TEST 2: Invalid foreign-key rejection (MatchmakingQueue.PlayerID -> Player)' AS '';

SELECT PlayerID FROM Player WHERE PlayerID = 99999;

START TRANSACTION;
INSERT INTO MatchmakingQueue (PlayerID, Region, SkillRating, JoinedAt, Status)
VALUES (99999, 'NA', 1000, '2026-12-20 10:00:00.000000', 'Waiting');
ROLLBACK;

SELECT '  Expected result: INSERT fails with foreign key constraint error.' AS '';
SELECT '  No orphaned queue entries are created.'                          AS '';
SELECT '' AS '';

SELECT 'TEST 3: Invalid foreign-key rejection (MatchParticipant.MatchID -> Matche)' AS '';

SELECT MatchID FROM Matche WHERE MatchID = 99999;

START TRANSACTION;
INSERT INTO MatchParticipant (MatchID, PlayerID, Team)
VALUES (99999, 1, 1);
ROLLBACK;

SELECT '  Expected result: INSERT fails with foreign key constraint error.' AS '';
SELECT '' AS '';

SELECT 'TEST 4: CHECK constraint rejection - SkillRating >= 0 (Player)' AS '';

START TRANSACTION;
INSERT INTO Player (Username, Region, SkillRating, Status)
VALUES ('NegativeRatingTest', 'NA', -50, 'Offline');
ROLLBACK;

SELECT '  Expected result: INSERT fails because SkillRating cannot be negative.' AS '';
SELECT '' AS '';

SELECT 'TEST 5: CHECK constraint rejection - Team > 0 (MatchParticipant)' AS '';

START TRANSACTION;
INSERT INTO MatchParticipant (MatchID, PlayerID, Team)
VALUES (1, 1, 0);
ROLLBACK;

SELECT '  Expected result: INSERT fails because Team must be positive.' AS '';
SELECT '' AS '';

SELECT 'TEST 6: CHECK constraint rejection - WinningTeam > 0 (MatchResult)' AS '';

START TRANSACTION;
INSERT INTO MatchResult (MatchID, WinningTeam, RecordedAt)
VALUES (1, 0, '2026-12-20 10:00:00.000000');
ROLLBACK;

SELECT '  Expected result: INSERT fails because WinningTeam must be positive.' AS '';
SELECT '' AS '';

SELECT 'TEST 7: DEFAULT values (SkillRating=1000, Status=Offline on Player)' AS '';

START TRANSACTION;
INSERT INTO Player (Username, Region)
VALUES ('DefaultTestPlayer', 'NA');

SELECT PlayerID, Username, SkillRating, Status
FROM Player
WHERE Username = 'DefaultTestPlayer';

ROLLBACK;

SELECT '  Expected result: SkillRating = 1000, Status = Offline (defaults applied).' AS '';
SELECT '  Test player is rolled back and not left in the database.'                AS '';
SELECT '' AS '';

SELECT 'TEST 8: DEFAULT value - Status = Waiting (MatchmakingQueue)' AS '';

START TRANSACTION;
INSERT INTO MatchmakingQueue (PlayerID, Region, SkillRating, JoinedAt)
VALUES (1, 'NA', 1000, '2026-12-20 11:00:00.000000');

SELECT QueueEntryID, PlayerID, Status
FROM MatchmakingQueue
WHERE PlayerID = 1 AND JoinedAt = '2026-12-20 11:00:00.000000';

ROLLBACK;

SELECT '  Expected result: Status = Waiting (default applied).' AS '';
SELECT '' AS '';

SELECT 'TEST 9: DEFAULT value - Status = InProgress (Matche)' AS '';

START TRANSACTION;
INSERT INTO Matche (Region, FormedAt)
VALUES ('NA', '2026-12-20 12:00:00.000000');

SELECT MatchID, Region, Status
FROM Matche
WHERE FormedAt = '2026-12-20 12:00:00.000000';

ROLLBACK;

SELECT '  Expected result: Status = InProgress (default applied).' AS '';
SELECT '' AS '';

SELECT '========================================' AS '';
SELECT '  All constraint tests completed.'      AS '';
SELECT '  All invalid inserts were rolled back.' AS '';
SELECT '  No test data remains in the database.' AS '';
SELECT '========================================' AS '';
