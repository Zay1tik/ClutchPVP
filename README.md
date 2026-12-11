# CLUTCH PVP

Serveur **FiveM PvP compétitif** en français : FFA, 1v1, 2v2, 5v5, matchmaking,
système Ranked/ELO, statistiques persistantes, interfaces NUI modernes et
administration sécurisée. Framework **standalone personnalisé** (aucun asset ni
code propriétaire tiers — identité 100% CLUTCH PVP).

> ⚠️ Projet **en développement**. La Phase 1 (architecture + ressources de base)
> est posée. Les modes de jeu et interfaces arrivent dans les phases suivantes.

## Stack technique
- **FXServer / FiveM**, Lua 5.4
- **ox_lib** (lib partagée) et **oxmysql** (accès base de données)
- **MariaDB / MySQL**
- **NUI** (HTML / CSS / JavaScript) pour les interfaces
- **Git** pour le versionnement

## Arborescence
```
CLUTCH_PVP/
├── server.cfg              # Config serveur (SANS secrets)
├── secrets.example.cfg     # Modèle des valeurs sensibles (à copier en secrets.cfg)
├── .gitignore
├── database/
│   └── schema.sql          # Schéma SQL initial
├── documentation/
│   ├── INSTALLATION.md
│   ├── CONFIGURATION.md
│   ├── ADMINISTRATION.md
│   └── DEVELOPMENT.md
└── resources/
    ├── [standalone]/ox_lib         # dépendance externe (à télécharger)
    ├── [database]/oxmysql          # dépendance externe (à télécharger)
    ├── [clutch_core]/              # noyau (core, identity, spawn, permissions)
    ├── [clutch_pvp]/               # modes de jeu + ranked + stats + rewards
    ├── [clutch_ui]/                # interfaces NUI
    ├── [clutch_admin]/             # admin, logs, sécurité
    └── [clutch_maps]/              # arènes / maps custom
```

## Démarrage rapide
1. Installe les dépendances externes (**ox_lib**, **oxmysql**) — voir `documentation/INSTALLATION.md`.
2. Crée la base de données et applique `database/schema.sql`.
3. Copie `secrets.example.cfg` → `secrets.cfg` et remplis-le (clé Cfx.re, mot de passe DB, RCON, ton grade fondateur).
4. Lance le serveur. La console doit afficher :
   `[clutch_core][INFO] Connexion base de données : OK`.

Détails complets : **`documentation/INSTALLATION.md`**.

## Sécurité
- Aucun secret n'est versionné (`secrets.cfg` est dans `.gitignore`).
- Toute action critique (stats, ELO, récompenses, grades) est **validée côté serveur**.
- Un grade annoncé par le client n'est jamais pris en compte.

## Feuille de route (phases)
| Phase | Contenu | Statut |
|------:|---------|--------|
| 1 | Installation & architecture | ✅ en cours |
| 2 | Core & identification | ⬜ |
| 3 | Lobby & spawn | ⬜ |
| 4 | Mode FFA | ⬜ |
| 5 | HUD & interfaces | ⬜ |
| 6 | Statistiques & SQL | ⬜ |
| 7 | Mode 1v1 | ⬜ |
| 8 | Modes 2v2 & 5v5 | ⬜ |
| 9 | Matchmaking | ⬜ |
| 10 | Ranked & ELO | ⬜ |
| 11 | Panel admin | ⬜ |
| 12 | Sécurité & optimisation | ⬜ |
| 13 | Tests & ouverture publique | ⬜ |

## Licence des dépendances
ox_lib (LGPL-3.0) et oxmysql (MIT) sont des projets tiers d'overextended,
téléchargés séparément et non inclus dans ce dépôt.
