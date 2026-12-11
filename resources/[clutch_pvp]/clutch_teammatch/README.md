# clutch_teammatch

**Exécuteur** de match par équipe (toute taille, 1v1 inclus). La file et la mise
en relation sont dans `clutch_matchmaking` ; ici on ne fait QUE lancer/dérouler
un match déjà formé.

**Statut :** Phase 8 (moteur), refactoré en **Phase 9** (exécuteur pur).

## Rôle
Instances isolées (routing bucket), manches best-of, score d'équipe, détection
du gagnant, fin auto, stats + historique, déconnexions.

## Export serveur
`startMatch(cfg, teamA, teamB)` (cfg = {mode, rounds, roundDelay, protection, arenas}), `isInMatch(src)`.
