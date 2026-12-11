-- ============================================================
--  CLUTCH PVP — Migration Phase 6 (historique des matchs)
--  À appliquer sur une base DÉJÀ créée avec un ancien schema.sql.
--  Pour une base NEUVE, schema.sql contient déjà ces changements : ne pas
--  exécuter cette migration.
--  Commande : mysql -u clutch -p clutch_pvp < database/migrations/001_phase6_history.sql
-- ============================================================

-- 1) result devient nullable (le FFA n'a pas de victoire/défaite).
ALTER TABLE `clutch_match_history`
    MODIFY `result` ENUM('win','loss','draw') NULL DEFAULT NULL;

-- 2) Index optimisé pour l'historique d'un joueur (filtre + tri).
--    (ignore l'erreur "Duplicate key name" si déjà présent)
ALTER TABLE `clutch_match_history`
    ADD INDEX `idx_player_time` (`player_id`, `played_at`);
