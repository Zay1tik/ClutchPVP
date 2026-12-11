-- ============================================================
--  CLUTCH PVP — Migration Phase 10 (Ranked / ELO)
--  À appliquer sur une base existante (base neuve : déjà dans schema.sql).
--  mysql -u clutch -p clutch_pvp < database/migrations/002_phase10_ranked.sql
-- ============================================================

-- Colonnes saison + compteur d'abandons sur les joueurs.
ALTER TABLE `clutch_players`
    ADD COLUMN `season_elo`      INT          NOT NULL DEFAULT 1000,
    ADD COLUMN `season_wins`     INT UNSIGNED NOT NULL DEFAULT 0,
    ADD COLUMN `season_losses`   INT UNSIGNED NOT NULL DEFAULT 0,
    ADD COLUMN `ranked_abandons` INT UNSIGNED NOT NULL DEFAULT 0,
    ADD INDEX `idx_season_elo` (`season_elo`);

-- Pénalités ELO en attente (abandons subis hors-ligne, appliqués à la reconnexion).
CREATE TABLE IF NOT EXISTS `clutch_ranked_penalties` (
    `id`         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64)  NOT NULL,
    `elo_delta`  INT          NOT NULL,
    `reason`     VARCHAR(64)  NOT NULL DEFAULT 'abandon',
    `created_at` TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_pen_identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Métadonnées serveur (numéro de saison courant, etc.).
CREATE TABLE IF NOT EXISTS `clutch_meta` (
    `k` VARCHAR(32)  NOT NULL,
    `v` VARCHAR(255) NOT NULL,
    PRIMARY KEY (`k`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT IGNORE INTO `clutch_meta` (`k`, `v`) VALUES ('season', '1');
