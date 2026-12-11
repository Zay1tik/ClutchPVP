# Configuration — CLUTCH PVP

## Où se configure quoi
| Élément | Fichier |
|--------|---------|
| Nom, slots, OneSync, ACE | `server.cfg` |
| Secrets (clé, DB, RCON, fondateur) | `secrets.cfg` (non versionné) |
| Options globales du noyau | `resources/[clutch_core]/clutch_core/shared/config.lua` |
| Grades & hiérarchie | `resources/[clutch_core]/clutch_permissions/shared/config.lua` |
| Point de spawn lobby | `resources/[clutch_core]/clutch_spawn/shared/config.lua` |
| Loadouts d'armes | `resources/[clutch_pvp]/clutch_weapons/config.lua` |
| ELO / divisions | `resources/[clutch_pvp]/clutch_ranked/config.lua` |
| Paliers de killstreak | `resources/[clutch_pvp]/clutch_killstreak/config.lua` |
| HUD (position, on/off) | `resources/[clutch_ui]/clutch_hud/config.lua` |

## Mode debug
Dans `clutch_core/shared/config.lua`, passe `Config.Debug = true` pour des logs
détaillés en console (uniquement en développement).

## Capacité joueurs
`sv_maxclients 128` dans `server.cfg`. Cible du projet ; la charge réelle dépend
de la machine et du réseau de ton hébergeur.
