CREATE DATABASE MatchArenaDB COLLATE Latin1_General_100_CI_AI_SC;
GO

USE MatchArenaDB;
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
