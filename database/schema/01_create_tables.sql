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
