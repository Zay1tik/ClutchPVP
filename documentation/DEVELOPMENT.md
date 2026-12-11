# Développement — CLUTCH PVP

## Conventions
- Préfixe des ressources : `clutch_*`.
- Préfixe des événements réseau : `clutch:` (ex: `clutch:identity:loaded`).
- Lua 5.4 activé (`lua54 'yes'` dans chaque `fxmanifest.lua`).
- Table globale partagée `Clutch` pour les utilitaires (voir
  `clutch_core/shared/utils.lua`).

## Dépendances entre ressources
```
ox_lib, oxmysql
   └── clutch_core
         ├── clutch_permissions
         ├── clutch_identity
         │     └── clutch_spawn, clutch_stats
         └── (tous les modules clutch_*)
```
`clutch_core` démarre toujours en premier. Chaque `fxmanifest.lua` déclare ses
`dependencies` pour garantir l'ordre.

## Exports disponibles (Phase 1)
| Ressource | Export | Rôle |
|-----------|--------|------|
| clutch_core | `getVersion()` | version du framework (client & serveur) |
| clutch_core | `log(level, msg)` | log serveur centralisé |
| clutch_identity | `getIdentifier(source)` | identifiant stable (serveur) |
| clutch_identity | `getProfile(source)` | profil complet en cache, SQL (serveur) |
| clutch_identity | `getField(source, field, default)` | lit un champ du profil (serveur) |
| clutch_identity | `setGrade(source, grade)` | change le grade en base + cache (serveur) |
| clutch_identity | `getProfile()` | profil public reçu, lecture seule (client) |
| clutch_permissions | `getGrade(source)` | grade d'un joueur (serveur) |
| clutch_permissions | `hasPermission(source, grade)` | contrôle de droits (serveur) |
| clutch_permissions | `setGrade(source, grade)` | attribution en mémoire (serveur) |
| clutch_lobby | `enter()` / `leave()` / `isInLobby()` | état lobby du joueur (client) |
| clutch_lobby | `getCount()` / `getPlayers()` | joueurs présents au lobby (serveur) |
| clutch_identity | `setField(source, field, value)` | écrit un champ whitelisté en base (serveur) |
| clutch_weapons | `giveLoadout(source, key?)` / `setPreferred` / `getPreferred` | loadouts (serveur) |
| clutch_stats | `addKill` / `addDeath` / `addResult` / `getStats` | stats persistantes (serveur) |
| clutch_killstreak | `addKill(source)` / `reset(source)` / `getStreak(source)` | séries (serveur) |
| clutch_ffa | `isInFFA(source)` | état FFA d'un joueur (serveur) |
| clutch_duel | `isInDuel(source)` | état duel d'un joueur (serveur) |
| clutch_teams | `getMembers`/`isInParty`/`isLeader`/`getSize`/`disband` | parties (serveur) |
| clutch_teammatch | `startMatch(cfg,teamA,teamB)` / `isInMatch(src)` | exécuteur de match + instances (serveur) |
| clutch_matchmaking | `registerMode`/`enqueue`/`dequeue` | files + mise en relation ELO (serveur) |

## Modes par équipe 2v2/5v5 (Phase 8)
- `clutch_teammatch` est un moteur générique : `clutch_2v2` et `clutch_5v5` ne font qu'enregistrer leur config (taille, manches, arènes) et exposer `/2v2`/`/5v5 queue|leave`.
- **Instances** : chaque match reçoit un *routing bucket* unique (`SetPlayerRoutingBucket`) ; les joueurs ne voient que leur match. Retour au bucket 0 à la fin.
- **Équilibrage** : snake draft par ELO pour les solos ; parties complètes = équipe. Matchmaking avancé = Phase 9.
- HUD : `clutch:team:score` / `clutch:team:end` réutilisent les widgets NUI du duel.
- Exclusion mutuelle FFA / duel / match équipe (gardes croisées via les exports `isInFFA`/`isInDuel`/`isInMatch`).

## Matchmaking (Phase 9)
- `clutch_matchmaking` centralise les files 1v1/2v2/5v5. `clutch_teammatch` est devenu un pur exécuteur (`startMatch`). Les modes 2v2/5v5 enregistrent leur config auprès du matchmaking.
- Mise en relation par ELO avec fenêtre élargissante (`EloBase`+`EloPerSec`×attente, plafond `EloMax`) → s'adapte à la population.
- Anti-matchs fantômes : revérification de la disponibilité de chaque joueur juste avant `startMatch`. Prune des unités dont un membre est indisponible.
- Commandes : `/queue <mode>`, `/cancel`, `/1v1 queue|leave`, `/2v2`, `/5v5`.
| clutch_hud | `notify(ntype, text)` | notification NUI (client) |
| clutch_identity | `flush(source)` | force l'écriture en base d'un joueur (serveur) |
| clutch_stats | `recordMatch(source, data)` / `getHistory(source, limit)` | historique des matchs (serveur) |

## Cache & écritures groupées (Phase 6)
- `clutch_identity` garde le profil en **cache** (source de vérité en jeu, lectures instantanées via `getProfile`/`getField`).
- Les mutations (`setField`, donc `clutch_stats:addKill/addDeath`) marquent des champs « dirty » et NE touchent PAS la base immédiatement.
- Un **flush** écrit tous les champs dirty en **UNE requête par joueur** : périodiquement (`Identity.FlushInterval`, défaut 30 s), à la déconnexion (await), et à l'arrêt de la ressource (`onResourceStop`).
- Le **temps de jeu** s'accumule à chaque flush (robuste aux crashs).
- `grade` (action admin) reste en écriture immédiate via `setGrade`.
- Base : `database/schema.sql` (installation neuve) ; `database/migrations/001_phase6_history.sql` (mise à jour d'une base existante).

## Interfaces NUI (Phase 5)
- Events serveur → HUD : `clutch:hud:show` / `clutch:hud:set` / `clutch:hud:hide` (clutch_ffa pousse mode, kills, morts, K/D, série, joueurs — données réelles).
- `clutch:ffa:killfeed` et `clutch:ffa:scoreboard` sont écoutés par clutch_hud / clutch_scoreboard (plus d'affichage natif).
- `clutch:notify` (serveur ou local) → notification. Les killstreaks passent par là.
- NUI d'affichage seul = pas de SetNuiFocus. Le focus/ESC/RegisterNUICallback seront utilisés pour le menu interactif (prochaine étape UI).
- Duel 1v1 : `clutch:duel:score` (barre de score) et `clutch:duel:end` (écran de fin) sont relayés à clutch_hud. Spawns/mort via `clutch:duel:spawn` / `clutch:duel:death` / `clutch:duel:return`.
- Aperçus visuels : `documentation/previews/`.

## Flux d'identification (Phase 2)
1. `playerConnecting` → clutch_identity vérifie les bans (table `clutch_bans`) via deferrals.
2. Le client, session réseau prête, déclenche `clutch:identity:clientReady`.
3. Le serveur charge **ou crée** la ligne `clutch_players`, la met en cache, transmet le grade à `clutch_permissions`, et renvoie un profil « public » (sous-ensemble sûr).
4. Le client reçoit `clutch:identity:loaded` puis émet `clutch:identity:clientProfileReady` pour le HUD (Phase 5).
5. `playerDropped` → le serveur ajoute le temps de session à `playtime`.

> Note FiveM : les globals du noyau (`Config`, `Clutch`, `CLUTCH`) ne sont PAS partagés entre ressources. Toute ressource qui en a besoin inclut les fichiers via `@clutch_core/shared/*.lua` dans ses `shared_scripts` (voir fxmanifest de clutch_identity).

## Règles anti-triche (rappel section 19)
- Valider tous les arguments reçus côté serveur (`Clutch.isNumberInRange`, etc.).
- Jamais de calcul de score/ELO côté client.
- Rate limiting sur les events sensibles (Phase 12, `clutch_security`).

## Avant de considérer une fonctionnalité « terminée »
1. Charger la ressource sans erreur console.
2. Tester en jeu (pas seulement lire le code).
3. Vérifier les dépendances.
4. Mettre à jour la doc concernée.
