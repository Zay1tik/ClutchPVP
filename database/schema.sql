-- ============================================================
--  CLUTCH PVP — Schéma SQL initial (MariaDB / MySQL)
--  Charset utf8mb4, moteur InnoDB (clés étrangères + transactions).
--  À exécuter UNE FOIS sur une base vide nommée (par défaut) clutch_pvp.
-- ============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ---------- Joueurs & profils (sections 13) ----------
CREATE TABLE IF NOT EXISTS `clutch_players` (
    `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier`    VARCHAR(64)  NOT NULL,              -- ex: license:xxxx (clé stable)
    `name`          VARCHAR(64)  NOT NULL DEFAULT 'Joueur',
    `kills`         INT UNSIGNED NOT NULL DEFAULT 0,
    `deaths`        INT UNSIGNED NOT NULL DEFAULT 0,
    `wins`          INT UNSIGNED NOT NULL DEFAULT 0,
    `losses`        INT UNSIGNED NOT NULL DEFAULT 0,
    `elo`           INT          NOT NULL DEFAULT 1000, -- autoritaire serveur
    `division`      VARCHAR(16)  NOT NULL DEFAULT 'Silver',
    `playtime`      INT UNSIGNED NOT NULL DEFAULT 0,    -- secondes
    `currency`      INT UNSIGNED NOT NULL DEFAULT 0,    -- monnaie boutique
    `season_elo`    INT          NOT NULL DEFAULT 1000, -- ELO de la saison courante
    `season_wins`   INT UNSIGNED NOT NULL DEFAULT 0,
    `season_losses` INT UNSIGNED NOT NULL DEFAULT 0,
    `ranked_abandons` INT UNSIGNED NOT NULL DEFAULT 0,
    `grade`         VARCHAR(16)  NOT NULL DEFAULT 'player',
    `created_at`    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_seen`     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uniq_identifier` (`identifier`),
    KEY `idx_elo` (`elo`),            -- classements rapides
    KEY `idx_kills` (`kills`),
    KEY `idx_season_elo` (`season_elo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------- Historique des matchs (sections 10, 13) ----------
CREATE TABLE IF NOT EXISTS `clutch_match_history` (
    `id`          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `player_id`   INT UNSIGNED    NOT NULL,
    `mode`        VARCHAR(16)     NOT NULL,             -- ffa | duel | 2v2 | 5v5
    `result`      ENUM('win','loss','draw') NULL DEFAULT NULL,  -- NULL = mode sans victoire/défaite (FFA)
    `kills`       SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `deaths`      SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `elo_before`  INT             NOT NULL DEFAULT 0,
    `elo_after`   INT             NOT NULL DEFAULT 0,
    `played_at`   TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_player_time` (`player_id`, `played_at`),  -- historique rapide (WHERE player_id ORDER BY played_at)
    KEY `idx_mode` (`mode`),
    CONSTRAINT `fk_match_player` FOREIGN KEY (`player_id`)
        REFERENCES `clutch_players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------- Bannissements (section 18) ----------
CREATE TABLE IF NOT EXISTS `clutch_bans` (
    `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier`  VARCHAR(64)  NOT NULL,
    `reason`      VARCHAR(255) NOT NULL DEFAULT 'Non spécifié',
    `banned_by`   VARCHAR(64)  NOT NULL,                -- identifier de l'admin
    `expires_at`  TIMESTAMP    NULL DEFAULT NULL,       -- NULL = permanent
    `created_at`  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_ban_identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------- Logs administratifs (section 18) ----------
CREATE TABLE IF NOT EXISTS `clutch_admin_logs` (
    `id`          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `admin`       VARCHAR(64)  NOT NULL,
    `action`      VARCHAR(32)  NOT NULL,                -- kick | ban | teleport | ...
    `target`      VARCHAR(64)  NULL,
    `detail`      VARCHAR(255) NULL,
    `created_at`  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_admin` (`admin`),
    KEY `idx_action` (`action`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------- Cosmétiques possédés (section 17 — aucun pay-to-win) ----------
CREATE TABLE IF NOT EXISTS `clutch_player_cosmetics` (
    `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `player_id`   INT UNSIGNED NOT NULL,
    `item_key`    VARCHAR(64)  NOT NULL,                -- ex: title_pro, killfx_neon
    `equipped`    TINYINT(1)   NOT NULL DEFAULT 0,
    `acquired_at` TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uniq_player_item` (`player_id`, `item_key`),
    CONSTRAINT `fk_cosmetic_player` FOREIGN KEY (`player_id`)
        REFERENCES `clutch_players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------- Pénalités ELO en attente (abandons hors-ligne) ----------
CREATE TABLE IF NOT EXISTS `clutch_ranked_penalties` (
    `id`         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64)  NOT NULL,
    `elo_delta`  INT          NOT NULL,
    `reason`     VARCHAR(64)  NOT NULL DEFAULT 'abandon',
    `created_at` TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_pen_identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------- Métadonnées serveur (saison courante...) ----------
CREATE TABLE IF NOT EXISTS `clutch_meta` (
    `k` VARCHAR(32)  NOT NULL,
    `v` VARCHAR(255) NOT NULL,
    PRIMARY KEY (`k`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT IGNORE INTO `clutch_meta` (`k`, `v`) VALUES ('season', '1');

SET FOREIGN_KEY_CHECKS = 1;
