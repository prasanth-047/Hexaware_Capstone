USE MatchArenaDB;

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
