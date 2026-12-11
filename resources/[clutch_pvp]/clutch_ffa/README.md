# clutch_ffa

Mode Free For All : arènes, respawn, killfeed, scoreboard, killstreaks.

**Statut :** implémenté en **Phase 4**. Affichage killfeed/scoreboard en natif pour l'instant ; version NUI « esports » en **Phase 5**.

## Dépendances
`clutch_core`, `clutch_identity`, `clutch_lobby`, `clutch_weapons`, `clutch_stats`, `clutch_killstreak`

## Fonctionnel (Phase 4)
- Arènes **configurables** dans `shared/config.lua` (center/radius + points de spawn) sans toucher au code.
- `/ffa join [arène]` et `/ffa leave` (retour lobby).
- Respawn automatique après délai configurable, avec protection de spawn.
- Détection des morts (rapportée par la victime, **validée serveur**), compteurs kills/morts de session.
- Killfeed, scoreboard (maintenir la touche scoreboard — Z par défaut), killstreaks.
- Stats persistantes (via clutch_stats), limite de zone de combat, gestion des déconnexions.

## À durcir plus tard
Anti-triche sur le rapport de mort → **Phase 12** (`clutch_security`). Menu de sélection arène/arme → **Phase 5** (NUI).
