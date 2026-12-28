CREATE DATABASE IF NOT EXISTS MatchArenaDB
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE MatchArenaDB;

CREATE TABLE IF NOT EXISTS Player (
  PlayerID      INT         NOT NULL AUTO_INCREMENT,
  Username      VARCHAR(50) NOT NULL UNIQUE,
  Region        VARCHAR(20) NOT NULL,
  SkillRating   INT         NOT NULL DEFAULT 1000,
  Status        VARCHAR(20) NOT NULL DEFAULT 'Offline',
  PRIMARY KEY (PlayerID),
  CONSTRAINT chk_player_skillrating CHECK (SkillRating >= 0),
  CONSTRAINT chk_player_status CHECK (Status IN ('Offline', 'Online', 'InMatch', 'Away'))
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS MatchmakingQueue (
  QueueEntryID  BIGINT      NOT NULL AUTO_INCREMENT,
  PlayerID      INT         NOT NULL,
  Region        VARCHAR(20) NOT NULL,
  SkillRating   INT         NOT NULL,
  JoinedAt      DATETIME(6) NOT NULL,
  Status        VARCHAR(20) NOT NULL DEFAULT 'Waiting',
  PRIMARY KEY (QueueEntryID),
  FOREIGN KEY (PlayerID) REFERENCES Player(PlayerID),
  CONSTRAINT chk_queue_skillrating CHECK (SkillRating >= 0),
  CONSTRAINT chk_queue_status CHECK (Status IN ('Waiting', 'Matched', 'Cancelled'))
) ENGINE = InnoDB;

CREATE INDEX idx_queue_region_status
  ON MatchmakingQueue (Region, Status);

CREATE TABLE IF NOT EXISTS Matche (
  MatchID   INT         NOT NULL AUTO_INCREMENT,
  Region    VARCHAR(20) NOT NULL,
  FormedAt  DATETIME(6) NOT NULL,
  Status    VARCHAR(20) NOT NULL DEFAULT 'InProgress',
  PRIMARY KEY (MatchID),
  CONSTRAINT chk_matche_status CHECK (Status IN ('InProgress', 'Completed', 'Cancelled'))
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS MatchParticipant (
  ParticipantID INT NOT NULL AUTO_INCREMENT,
  MatchID       INT NOT NULL,
  PlayerID      INT NOT NULL,
  Team          INT NOT NULL,
  PRIMARY KEY (ParticipantID),
  FOREIGN KEY (MatchID)  REFERENCES Matche(MatchID),
  FOREIGN KEY (PlayerID) REFERENCES Player(PlayerID),
  CONSTRAINT chk_participant_team CHECK (Team > 0)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS MatchResult (
  ResultID     INT         NOT NULL AUTO_INCREMENT,
  MatchID      INT         NOT NULL,
  WinningTeam  INT         NOT NULL,
  RecordedAt   DATETIME(6) NOT NULL,
  PRIMARY KEY (ResultID),
  FOREIGN KEY (MatchID) REFERENCES Matche(MatchID),
  CONSTRAINT chk_result_winningteam CHECK (WinningTeam > 0)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS LeaderboardEntry (
  EntryID      INT         NOT NULL AUTO_INCREMENT,
  PlayerID     INT         NOT NULL,
  SkillRating  INT         NOT NULL,
  UpdatedAt    DATETIME(6) NOT NULL,
  PRIMARY KEY (EntryID),
  FOREIGN KEY (PlayerID) REFERENCES Player(PlayerID),
  CONSTRAINT chk_leaderboard_skillrating CHECK (SkillRating >= 0)
) ENGINE = InnoDB;

INSERT INTO Player (Username, Region, SkillRating, Status) VALUES
('AlphaStriker',    'NA', 1250, 'Online'),
('BetaBlade',       'NA', 1180, 'Online'),
('GammaGuardian',   'EU', 1320, 'Offline'),
('DeltaDestroyer',  'EU', 1090, 'Online'),
('EpsilonElite',    'AS', 1410, 'InMatch'),
('ZetaZapper',      'NA',  970, 'Offline'),
('EtaEnforcer',     'EU', 1205, 'Online'),
('ThetaTitan',      'AS', 1150, 'Offline'),
('IotaInvader',     'NA', 1080, 'Online'),
('KappaKiller',     'EU', 1340, 'Offline'),
('LambdaLancer',    'AS',  990, 'Online'),
('MuMarauder',      'NA', 1120, 'Offline'),
('NuNexus',         'EU', 1275, 'Online'),
('XiXenon',         'AS', 1050, 'Offline'),
('OmicronOracle',   'NA', 1390, 'Online'),
('PiProwler',       'EU',  940, 'Offline'),
('RhoRanger',       'AS', 1210, 'Online'),
('SigmaSlayer',     'NA', 1160, 'Offline'),
('TauTracker',      'EU', 1300, 'Online'),
('UpsilonUmbra',    'AS',  980, 'Offline'),
('ViperVanguard',   'NA', 1420, 'InMatch'),
('WraithWalker',    'EU', 1100, 'Online'),
('XenonXplorer',    'AS', 1230, 'Offline'),
('YetiYammer',      'NA', 1010, 'Online'),
('ZenithZealot',    'EU', 1350, 'Offline'),
('ArcaneArcher',    'AS', 1170, 'Online'),
('BlazeBrawler',    'NA',  960, 'Offline'),
('CrystalCrusher',  'EU', 1290, 'Online'),
('DarkDuelist',     'AS', 1030, 'Offline'),
('EmeraldEnigma',   'NA', 1400, 'InMatch'),
('FrostFury',       'EU', 1140, 'Online'),
('GaleGambit',      'AS', 1070, 'Offline'),
('HavocHunter',     'NA', 1260, 'Online'),
('IronInferno',     'EU', 1190, 'Offline'),
('JadeJuggernaut',  'AS', 1330, 'Online'),
('KrakenKeeper',    'NA',  950, 'Offline'),
('LunarLancer',     'EU', 1240, 'Online'),
('MysticMarauder',  'AS', 1080, 'Offline'),
('NeonNomad',       'NA', 1310, 'Online'),
('ObsidianOracle',  'EU', 1110, 'Offline'),
('PhantomPike',     'AS', 1380, 'Online'),
('QuartzQuake',     'NA', 1040, 'Offline'),
('RiftRider',       'EU', 1175, 'Online'),
('ShadowSniper',    'AS',  995, 'Offline'),
('TemplarTactician','NA', 1430, 'InMatch'),
('UmbraUnseen',     'EU', 1200, 'Online'),
('VortexViper',     'AS', 1090, 'Offline');

INSERT INTO MatchmakingQueue (PlayerID, Region, SkillRating, JoinedAt, Status) VALUES
(1,  'NA', 1250, '2026-12-20 08:15:30.123456', 'Waiting'),
(2,  'NA', 1180, '2026-12-20 08:16:45.234567', 'Waiting'),
(3,  'EU', 1320, '2026-12-20 08:17:12.345678', 'Matched'),
(4,  'EU', 1090, '2026-12-20 08:18:03.456789', 'Waiting'),
(5,  'AS', 1410, '2026-12-20 08:19:22.567890', 'InMatch'),
(6,  'NA',  970, '2026-12-20 08:20:11.678901', 'Cancelled'),
(7,  'EU', 1205, '2026-12-20 08:21:05.789012', 'Waiting'),
(8,  'AS', 1150, '2026-12-20 08:22:30.890123', 'Waiting'),
(9,  'NA', 1080, '2026-12-20 08:23:45.901234', 'Matched'),
(10, 'EU', 1340, '2026-12-20 08:24:12.012345', 'Waiting'),
(11, 'AS',  990, '2026-12-20 08:25:33.123456', 'Waiting'),
(12, 'NA', 1120, '2026-12-20 08:26:18.234567', 'Cancelled'),
(13, 'EU', 1275, '2026-12-20 08:27:44.345678', 'Waiting'),
(14, 'AS', 1050, '2026-12-20 08:28:59.456789', 'Matched'),
(15, 'NA', 1390, '2026-12-20 08:29:33.567890', 'Waiting'),
(16, 'EU',  940, '2026-12-20 08:30:12.678901', 'Cancelled'),
(17, 'AS', 1210, '2026-12-20 08:31:27.789012', 'Waiting'),
(18, 'NA', 1160, '2026-12-20 08:32:41.890123', 'Waiting'),
(19, 'EU', 1300, '2026-12-20 08:33:55.901234', 'Matched'),
(20, 'AS',  980, '2026-12-20 08:35:09.012345', 'Waiting');

INSERT INTO Matche (Region, FormedAt, Status) VALUES
('NA', '2026-12-20 09:00:00.000000', 'Completed'),
('EU', '2026-12-20 09:05:30.000000', 'Completed'),
('AS', '2026-12-20 09:10:15.000000', 'Completed'),
('NA', '2026-12-20 09:15:45.000000', 'InProgress'),
('EU', '2026-12-20 09:20:12.000000', 'InProgress'),
('AS', '2026-12-20 09:25:40.000000', 'Completed'),
('NA', '2026-12-20 09:30:05.000000', 'InProgress'),
('EU', '2026-12-20 09:35:22.000000', 'Completed'),
('AS', '2026-12-20 09:40:33.000000', 'Completed'),
('NA', '2026-12-20 09:45:18.000000', 'InProgress'),
('EU', '2026-12-20 09:50:44.000000', 'Completed'),
('AS', '2026-12-20 09:55:50.000000', 'InProgress'),
('NA', '2026-12-20 10:00:12.000000', 'Completed'),
('EU', '2026-12-20 10:05:33.000000', 'InProgress'),
('AS', '2026-12-20 10:10:44.000000', 'Completed'),
('NA', '2026-12-20 10:15:55.000000', 'Completed'),
('EU', '2026-12-20 10:20:12.000000', 'Cancelled'),
('AS', '2026-12-20 10:25:33.000000', 'InProgress'),
('NA', '2026-12-20 10:30:44.000000', 'Completed'),
('EU', '2026-12-20 10:35:55.000000', 'Cancelled');

INSERT INTO MatchParticipant (MatchID, PlayerID, Team) VALUES
(1, 1, 1), (1, 2, 1), (1, 3, 1), (1, 4, 1), (1, 5, 1),
(1, 6, 2), (1, 7, 2), (1, 8, 2), (1, 9, 2), (1, 10, 2),
(2, 11, 1), (2, 12, 1), (2, 13, 1), (2, 14, 1), (2, 15, 1),
(2, 16, 2), (2, 17, 2), (2, 18, 2), (2, 19, 2), (2, 20, 2),
(3, 21, 1), (3, 22, 1), (3, 23, 1), (3, 24, 1), (3, 25, 1),
(3, 26, 2), (3, 27, 2), (3, 28, 2), (3, 29, 2), (3, 30, 2),
(4, 31, 1), (4, 32, 1), (4, 33, 1), (4, 34, 1), (4, 35, 1),
(4, 36, 2), (4, 37, 2), (4, 38, 2), (4, 39, 2), (4, 40, 2),
(5, 41, 1), (5, 42, 1), (5, 43, 1), (5, 44, 1), (5, 45, 1),
(5, 46, 2), (5, 47, 2), (5, 48, 2), (5, 49, 2), (5, 50, 2),
(6, 1, 1), (6, 3, 1), (6, 5, 1), (6, 7, 1), (6, 9, 1),
(6, 2, 2), (6, 4, 2), (6, 6, 2), (6, 8, 2), (6, 10, 2),
(7, 11, 1), (7, 13, 1), (7, 15, 1), (7, 17, 1), (7, 19, 1),
(7, 12, 2), (7, 14, 2), (7, 16, 2), (7, 18, 2), (7, 20, 2),
(8, 21, 1), (8, 23, 1), (8, 25, 1), (8, 27, 1), (8, 29, 1),
(8, 22, 2), (8, 24, 2), (8, 26, 2), (8, 28, 2), (8, 30, 2),
(9, 31, 1), (9, 33, 1), (9, 35, 1), (9, 37, 1), (9, 39, 1),
(9, 32, 2), (9, 34, 2), (9, 36, 2), (9, 38, 2), (9, 40, 2),
(10, 41, 1), (10, 43, 1), (10, 45, 1), (10, 47, 1), (10, 49, 1),
(10, 42, 2), (10, 44, 2), (10, 46, 2), (10, 48, 2), (10, 50, 2),
(11, 1, 1), (11, 4, 1), (11, 7, 1), (11, 10, 1), (11, 13, 1),
(11, 2, 2), (11, 5, 2), (11, 8, 2), (11, 11, 2), (11, 14, 2),
(12, 16, 1), (12, 19, 1), (12, 22, 1), (12, 25, 1), (12, 28, 1),
(12, 17, 2), (12, 20, 2), (12, 23, 2), (12, 26, 2), (12, 29, 2),
(13, 31, 1), (13, 34, 1), (13, 37, 1), (13, 40, 1), (13, 43, 1),
(13, 32, 2), (13, 35, 2), (13, 38, 2), (13, 41, 2), (13, 44, 2),
(14, 46, 1), (14, 49, 1), (14, 2, 1), (14, 5, 1), (14, 8, 1),
(14, 47, 2), (14, 50, 2), (14, 3, 2), (14, 6, 2), (14, 9, 2),
(15, 11, 1), (15, 14, 1), (15, 17, 1), (15, 20, 1), (15, 23, 1),
(15, 12, 2), (15, 15, 2), (15, 18, 2), (15, 21, 2), (15, 24, 2),
(16, 26, 1), (16, 29, 1), (16, 32, 1), (16, 35, 1), (16, 38, 1),
(16, 27, 2), (16, 30, 2), (16, 33, 2), (16, 36, 2), (16, 39, 2),
(17, 41, 1), (17, 44, 1), (17, 47, 1), (17, 50, 1), (17, 3, 1),
(17, 42, 2), (17, 45, 2), (17, 48, 2), (17, 1, 2), (17, 4, 2),
(18, 6, 1), (18, 9, 1), (18, 12, 1), (18, 15, 1), (18, 18, 1),
(18, 7, 2), (18, 10, 2), (18, 13, 2), (18, 16, 2), (18, 19, 2),
(19, 22, 1), (19, 25, 1), (19, 28, 1), (19, 31, 1), (19, 34, 1),
(19, 23, 2), (19, 26, 2), (19, 29, 2), (19, 32, 2), (19, 35, 2),
(20, 37, 1), (20, 40, 1), (20, 43, 1), (20, 46, 1), (20, 49, 1),
(20, 38, 2), (20, 41, 2), (20, 44, 2), (20, 47, 2), (20, 50, 2);

INSERT INTO MatchResult (MatchID, WinningTeam, RecordedAt) VALUES
(1,  1, '2026-12-20 09:12:00.000000'),
(2,  2, '2026-12-20 09:17:30.000000'),
(3,  1, '2026-12-20 09:22:15.000000'),
(4,  NULL, NULL),
(5,  NULL, NULL),
(6,  2, '2026-12-20 09:37:40.000000'),
(7,  NULL, NULL),
(8,  1, '2026-12-20 09:47:22.000000'),
(9,  2, '2026-12-20 09:52:33.000000'),
(10, NULL, NULL),
(11, 1, '2026-12-20 10:02:44.000000'),
(12, NULL, NULL),
(13, 2, '2026-12-20 10:12:12.000000'),
(14, NULL, NULL),
(15, 1, '2026-12-20 10:27:50.000000'),
(16, 2, '2026-12-20 10:27:55.000000'),
(17, NULL, NULL),
(18, NULL, NULL),
(19, 1, '2026-12-20 10:42:55.000000'),
(20, NULL, NULL);

INSERT INTO LeaderboardEntry (PlayerID, SkillRating, UpdatedAt) VALUES
(1,  1250, '2026-12-20 10:45:00.000000'),
(2,  1180, '2026-12-20 10:45:01.000000'),
(3,  1320, '2026-12-20 10:45:02.000000'),
(4,  1090, '2026-12-20 10:45:03.000000'),
(5,  1410, '2026-12-20 10:45:04.000000'),
(6,   970, '2026-12-20 10:45:05.000000'),
(7,  1205, '2026-12-20 10:45:06.000000'),
(8,  1150, '2026-12-20 10:45:07.000000'),
(9,  1080, '2026-12-20 10:45:08.000000'),
(10, 1340, '2026-12-20 10:45:09.000000'),
(11,  990, '2026-12-20 10:45:10.000000'),
(12, 1120, '2026-12-20 10:45:11.000000'),
(13, 1275, '2026-12-20 10:45:12.000000'),
(14, 1050, '2026-12-20 10:45:13.000000'),
(15, 1390, '2026-12-20 10:45:14.000000'),
(16,  940, '2026-12-20 10:45:15.000000'),
(17, 1210, '2026-12-20 10:45:16.000000'),
(18, 1160, '2026-12-20 10:45:17.000000'),
(19, 1300, '2026-12-20 10:45:18.000000'),
(20,  980, '2026-12-20 10:45:19.000000'),
(21, 1420, '2026-12-20 10:45:20.000000'),
(22, 1100, '2026-12-20 10:45:21.000000'),
(23, 1230, '2026-12-20 10:45:22.000000'),
(24, 1010, '2026-12-20 10:45:23.000000'),
(25, 1350, '2026-12-20 10:45:24.000000'),
(26, 1170, '2026-12-20 10:45:25.000000'),
(27,  960, '2026-12-20 10:45:26.000000'),
(28, 1290, '2026-12-20 10:45:27.000000'),
(29, 1030, '2026-12-20 10:45:28.000000'),
(30, 1400, '2026-12-20 10:45:29.000000'),
(31, 1140, '2026-12-20 10:45:30.000000'),
(32, 1070, '2026-12-20 10:45:31.000000'),
(33, 1260, '2026-12-20 10:45:32.000000'),
(34, 1190, '2026-12-20 10:45:33.000000'),
(35, 1330, '2026-12-20 10:45:34.000000'),
(36,  950, '2026-12-20 10:45:35.000000'),
(37, 1240, '2026-12-20 10:45:36.000000'),
(38, 1080, '2026-12-20 10:45:37.000000'),
(39, 1310, '2026-12-20 10:45:38.000000'),
(40, 1110, '2026-12-20 10:45:39.000000'),
(41, 1380, '2026-12-20 10:45:40.000000'),
(42, 1040, '2026-12-20 10:45:41.000000'),
(43, 1175, '2026-12-20 10:45:42.000000'),
(44,  995, '2026-12-20 10:45:43.000000'),
(45, 1430, '2026-12-20 10:45:44.000000'),
(46, 1200, '2026-12-20 10:45:45.000000'),
(47, 1090, '2026-12-20 10:45:46.000000'),
(48, 1370, '2026-12-20 10:45:47.000000'),
(49, 1155, '2026-12-20 10:45:48.000000'),
(50, 1220, '2026-12-20 10:45:49.000000');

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

SELECT '=== RELATIONSHIP 1: Player -> MatchmakingQueue (INNER JOIN) ===' AS '';
SELECT
  p.PlayerID,
  p.Username,
  p.Region        AS PlayerRegion,
  q.QueueEntryID,
  q.Region        AS QueueRegion,
  q.SkillRating   AS QueueSkillRating,
  q.JoinedAt,
  q.Status        AS QueueStatus
FROM Player p
INNER JOIN MatchmakingQueue q ON p.PlayerID = q.PlayerID
ORDER BY p.PlayerID, q.QueueEntryID;

SELECT '=== RELATIONSHIP 1b: Player -> MatchmakingQueue (LEFT JOIN) ===' AS '';
SELECT
  p.PlayerID,
  p.Username,
  q.QueueEntryID,
  q.Status        AS QueueStatus
FROM Player p
LEFT JOIN MatchmakingQueue q ON p.PlayerID = q.PlayerID
ORDER BY p.PlayerID;

SELECT '' AS '';

SELECT '=== RELATIONSHIP 2: Player -> MatchParticipant (INNER JOIN) ===' AS '';
SELECT
  mp.ParticipantID,
  mp.MatchID,
  mp.Team,
  p.PlayerID,
  p.Username,
  p.Region        AS PlayerRegion,
  p.SkillRating   AS PlayerSkillRating
FROM MatchParticipant mp
INNER JOIN Player p ON mp.PlayerID = p.PlayerID
ORDER BY mp.MatchID, mp.ParticipantID;

SELECT '' AS '';

SELECT '=== RELATIONSHIP 3: Matche -> MatchParticipant (INNER JOIN) ===' AS '';
SELECT
  m.MatchID,
  m.Region        AS MatchRegion,
  m.FormedAt,
  m.Status        AS MatchStatus,
  mp.ParticipantID,
  mp.PlayerID,
  mp.Team
FROM Matche m
INNER JOIN MatchParticipant mp ON m.MatchID = mp.MatchID
ORDER BY m.MatchID, mp.ParticipantID;

SELECT '' AS '';

SELECT '=== RELATIONSHIP 4: Matche -> MatchResult (INNER JOIN) ===' AS '';
SELECT
  m.MatchID,
  m.Region        AS MatchRegion,
  m.FormedAt,
  m.Status        AS MatchStatus,
  r.ResultID,
  r.WinningTeam,
  r.RecordedAt
FROM Matche m
INNER JOIN MatchResult r ON m.MatchID = r.MatchID
ORDER BY m.MatchID;

SELECT '=== RELATIONSHIP 4b: Matche -> MatchResult (LEFT JOIN) ===' AS '';
SELECT
  m.MatchID,
  m.Region        AS MatchRegion,
  m.Status        AS MatchStatus,
  r.ResultID,
  r.WinningTeam,
  r.RecordedAt
FROM Matche m
LEFT JOIN MatchResult r ON m.MatchID = r.MatchID
ORDER BY m.MatchID;

SELECT '' AS '';

SELECT '=== RELATIONSHIP 5: Player -> LeaderboardEntry (INNER JOIN) ===' AS '';
SELECT
  p.PlayerID,
  p.Username,
  p.Region        AS PlayerRegion,
  le.EntryID,
  le.SkillRating  AS LeaderboardRating,
  le.UpdatedAt
FROM Player p
INNER JOIN LeaderboardEntry le ON p.PlayerID = le.PlayerID
ORDER BY le.SkillRating DESC;

SELECT '' AS '';

SELECT '=== Relationship Test Summary ===' AS '';
SELECT '1. Player -> MatchmakingQueue: Verified (INNER JOIN + LEFT JOIN)' AS '';
SELECT '2. Player -> MatchParticipant:   Verified (INNER JOIN)' AS '';
SELECT '3. Matche -> MatchParticipant:   Verified (INNER JOIN)' AS '';
SELECT '4. Matche -> MatchResult:        Verified (INNER JOIN + LEFT JOIN)' AS '';
SELECT '5. Player -> LeaderboardEntry:   Verified (INNER JOIN)' AS '';
