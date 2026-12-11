# CLUTCH PVP

Serveur **FiveM PvP compétitif** en français : FFA, 1v1, 2v2, 5v5, matchmaking,
système Ranked/ELO, statistiques persistantes, interfaces NUI modernes et
administration sécurisée. Framework **standalone personnalisé** (aucun asset ni
code propriétaire tiers — identité 100% CLUTCH PVP).

> **État : fonctionnellement complet (v1.0.0).** Les 13 phases de développement
> sont posées. Il reste à **tester en jeu** sur un hébergement FiveM et à
> **ouvrir** (voir `documentation/TESTS.md` et `documentation/OUVERTURE.md`).

## Fonctionnalités
- **Lobby** sécurisé (zone sûre, armes désactivées) et spawn géré.
- **Modes de jeu** : FFA (mêlée), **1v1** (duel entre amis), **2v2 / 5v5** par
  équipes dans des **instances séparées** (routing buckets).
- **Matchmaking** par ELO (tolérance qui s'élargit avec l'attente, équilibrage
  d'équipes, anti-ghost).
- **Ranked / ELO** calculé **côté serveur** : 8 divisions (Bronze → Challenger),
  pénalité d'abandon robuste, **saisons** avec récompenses et remise à zéro.
- **Stats persistantes** : kills, morts, K/D, victoires/défaites, historique de
  matchs, temps de jeu, monnaie.
- **Interfaces NUI** esports (noir + violet / bleu) : HUD, killfeed, scoreboard,
  barre de score, écrans de fin, notifications, **panel admin** interactif.
- **Panel admin** sécurisé : joueurs, fiches, téléport, kick, ban temp/perm,
  déban, grades, ELO, monnaie, reset stats, **journal** des actions.
- **Anti-triche** centralisé : rate limiting, validation d'arguments,
  durcissement des rapports de mort, **flags + alertes admin** (jamais de ban
  automatique).

## Stack technique
- **FXServer / FiveM**, Lua 5.4
- **ox_lib** (lib partagée) et **oxmysql** (accès base de données)
- **MariaDB / MySQL**
- **NUI** (HTML / CSS / JavaScript) pour les interfaces
- **Git** pour le versionnement

## Arborescence
```
CLUTCH_PVP/
├── server.cfg              # Config serveur (SANS secrets) — ordre de démarrage
├── secrets.example.cfg     # Modèle des valeurs sensibles (à copier en secrets.cfg)
├── .gitignore
├── database/
│   ├── schema.sql          # Schéma SQL complet (final)
│   └── migrations/         # Migrations ordonnées pour bases existantes
├── documentation/
│   ├── INSTALLATION.md     # Mise en place de bout en bout
│   ├── CONFIGURATION.md    # Réglages (arènes, loadouts, ELO...)
│   ├── ADMINISTRATION.md   # Grades + panel admin
│   ├── SECURITE.md         # Anti-triche + optimisation
│   ├── TESTS.md            # Checklist de tests par système
│   ├── OUVERTURE.md        # Profilage + checklist d'ouverture publique
│   ├── DEVELOPMENT.md      # Conventions de dev
│   └── HEBERGEMENT.md      # Choix d'hébergement
└── resources/
    ├── [standalone]/ox_lib         # dépendance externe (à télécharger)
    ├── [database]/oxmysql          # dépendance externe (à télécharger)
    ├── [clutch_core]/              # core, identity, spawn, permissions
    ├── [clutch_pvp]/               # modes, matchmaking, ranked, stats, weapons...
    ├── [clutch_ui]/                # HUD, scoreboard (NUI)
    ├── [clutch_admin]/             # admin, logs, security
    └── [clutch_maps]/              # arènes / maps custom
```

## Démarrage rapide
1. Installe les dépendances externes (**ox_lib**, **oxmysql**).
2. Crée la base et applique `database/schema.sql`.
3. Copie `secrets.example.cfg` → `secrets.cfg` et remplis-le (clé Cfx.re, mot de
   passe DB, RCON, ton grade fondateur).
4. Lance le serveur. La console doit afficher :
   `[clutch_core][INFO] Connexion base de données : OK`.

Détails complets : **`documentation/INSTALLATION.md`**.

## Commandes principales
| Commande | Rôle |
|---|---|
| `/ffa join [arène]` · `/ffa leave` | Rejoindre / quitter la mêlée |
| `/loadout [rifle\|sniper]` | Choisir son équipement |
| `/duel invite <id>` · `accept` · `decline` · `leave` | Duel 1v1 entre amis |
| `/party invite <id>` · `accept` · `leave` · `kick` · `list` | Gérer son équipe |
| `/queue <1v1\|2v2\|5v5>` · `/1v1` · `/2v2` · `/5v5` · `/cancel` | Matchmaking |
| `/rank` · `/top [season]` | Classement ELO |
| `/season end` | (admin) Clôturer la saison |
| `/admin` | Ouvrir le panel admin (selon grade) |

## Sécurité
- Aucun secret n'est versionné (`secrets.cfg` est dans `.gitignore`).
- Toute action critique (stats, ELO, récompenses, grades, admin) est **validée
  côté serveur**. Un grade annoncé par le client n'est jamais pris en compte.
- Anti-triche centralisé (`clutch_security`) : voir `documentation/SECURITE.md`.

## Feuille de route (phases) — **toutes posées**
| Phase | Contenu | Statut |
|------:|---------|--------|
| 1 | Installation & architecture | ✅ |
| 2 | Core & identification | ✅ |
| 3 | Lobby & spawn | ✅ |
| 4 | Mode FFA | ✅ |
| 5 | HUD & interfaces | ✅ |
| 6 | Statistiques & SQL | ✅ |
| 7 | Mode 1v1 | ✅ |
| 8 | Modes 2v2 & 5v5 | ✅ |
| 9 | Matchmaking | ✅ |
| 10 | Ranked & ELO | ✅ |
| 11 | Panel admin | ✅ |
| 12 | Sécurité & optimisation | ✅ |
| 13 | Tests & ouverture publique | ✅ (docs prêtes — tests en jeu à faire par l'hébergeur) |

> Les tests **en jeu** et le profilage **charge réelle** nécessitent un FXServer
> lancé : ils se font sur ton hébergement (voir `TESTS.md` / `OUVERTURE.md`).

## Licence des dépendances
ox_lib (LGPL-3.0) et oxmysql (MIT) sont des projets tiers d'overextended,
téléchargés séparément et non inclus dans ce dépôt.
