# Administration — CLUTCH PVP

> Le panel admin complet arrive en **Phase 11**. Ce document décrit le modèle
> de permissions déjà en place.

## Hiérarchie des grades
Du plus faible au plus fort (poids croissant) :
`support < moderator < admin < manager < founder`.

Un grade hérite des droits du grade inférieur (voir `add_principal` dans
`server.cfg`). L'attribution d'un joueur à un grade se fait :
- via ACE dans `secrets.cfg` (`add_principal identifier.license:... group.xxx`),
- et/ou via la base `clutch_players.grade` (câblé en Phase 11).

## Principe de sécurité
- Toute action sensible sera **journalisée** (table `clutch_admin_logs`).
- Le serveur ne fait jamais confiance à un grade envoyé par le client.
- Pas de bannissement automatique sur signal incertain : alertes + revue admin.
