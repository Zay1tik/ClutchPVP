# clutch_duel

Mode 1v1 (duel) : invitations, manches, score en direct, écran de fin, historique.

**Statut :** implémenté en **Phase 7**. Sélection arène/équipement en commande ; menu NUI plus tard.

## Dépendances
`clutch_core`, `clutch_identity`, `clutch_lobby`, `clutch_weapons`, `clutch_stats`

## Commandes (serveur)
- `/duel invite <id> [arène] [manches]` — défier un joueur.
- `/duel accept` / `/duel decline` — répondre à une invitation.
- `/duel leave` — abandonner (l'adversaire gagne par forfait).

## Fonctionnel
- Invitation avec expiration (30 s), accept/refus, anti-double-duel + exclusion FFA.
- Manches best-of configurables, spawns opposés, protection de spawn, score en direct (HUD).
- Détection du gagnant, écran de fin NUI, stats (wins/losses) + historique (`recordMatch`, mode `duel`).
- Retour auto au lobby, gestion des déconnexions (forfait).

## Export
`exports.clutch_duel:isInDuel(source)` (serveur).
