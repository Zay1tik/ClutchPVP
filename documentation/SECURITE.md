# Sécurité & optimisation (Phase 12)

## Couche anti-triche centralisée — `clutch_security`
Toutes les ressources passent par ses **exports serveur**. Principe de base :
on ne fait **jamais** confiance à un argument venu du client, et on ne
**bannit jamais** automatiquement — on compte, on journalise, on **alerte les
admins** pour une revue humaine.

### Exports disponibles
| Export | Rôle |
|---|---|
| `allow(src, key)` | Rate limiting à fenêtre glissante. Renvoie `false` si le quota de la clé est dépassé. |
| `flag(src, reason, detail)` | Signale un comportement suspect : journalise (`clutch_admin_logs`, action `suspect`) + alerte les admins en jeu. Jamais de ban. |
| `flagCount(src)` | Nombre de signalements récents d'un joueur. |
| `int / num / str / oneOf` | Validation + assainissement d'arguments. |
| `deathCheck(victim, killer, key)` | Plausibilité d'un rapport de mort (voir plus bas). |

### Limites par défaut (`clutch_security/config.lua`, `Security.Limits`)
Pensées pour du jeu **normal** ; au-delà = anormal (spam / forge). Ex :
`ffa:death` 8/10 s, `ffa:kill` 14/10 s, `cmd:queue` 12/10 s, `cmd:invite` 10/10 s.
Les signalements retombent avec le temps (`Security.FlagWindow`), et une alerte
**renforcée** est émise au-delà de `Security.AlertThreshold` flags récents.

## Durcissement des rapports de mort (point laissé ouvert en Phase 4)
En FiveM, la mort est signalée par le **client de la victime**. Un tricheur
pourrait donc forger des morts pour gonfler les kills d'un complice. Parade
appliquée dans `clutch_ffa` (serveur) :
1. L'argument `killerId` est assaini (`security:int`).
2. `security:deathCheck` vérifie : la victime existe et ne **spamme pas** ses
   morts ; le tueur déclaré est un **autre joueur connecté** et n'enchaîne pas
   les kills à une **cadence impossible**.
3. `victimOk = false` → le rapport est **ignoré** (spam/forge).
   `creditKiller = false` → la mort est comptée mais le **kill n'est pas crédité**
   (tueur douteux). Dans tous les cas douteux, un **flag** est levé.

Les duels et matchs d'équipe sont déjà protégés par un **verrou d'état de
manche** (`roundState`) qui empêche tout double rapport ; le rate limiting y
reste disponible pour les commandes (`cmd:invite`, `cmd:queue`).

## Rappels de sécurité déjà en place (phases précédentes)
- **Permissions** : toute action admin re-vérifie le grade **côté serveur**
  (`clutch_permissions`). Le grade envoyé au NUI ne sert qu'à l'affichage.
- **Récompenses / stats** : l'ELO est calculé **côté serveur** (`clutch_ranked`) ;
  les écritures de stats passent par `identity:setField` avec **liste blanche**
  de colonnes (pas d'injection de colonne). Ces écritures ne sont pas des events
  réseau : un client ne peut pas les déclencher.
- **Téléportation admin** : aller-retour de coordonnées côté serveur, impossible
  de forger une destination pour téléporter autrui.
- **Secrets** : aucune clé secrète dans les fichiers client (`secrets.cfg`
  gitignored, jamais poussé).

## Optimisation (cible 128 joueurs)
Revue des ressources existantes — l'essentiel était déjà optimisé dans les
phases précédentes :
- **Boucles client** gardées : le lobby ne désactive les contrôles (`Wait(0)`)
  que *pendant* le séjour au lobby, sinon `Wait(500)`. La zone FFA tourne à
  `Wait(1000)` en combat, `Wait(2000)` hors combat.
- **Pas de boucle permanente inutile** : HUD/killfeed/scoreboard sont
  **pilotés par événements** (mort / join / leave), jamais par frame.
- **SQL** : écritures d'identité **groupées et throttlées** (cache + dirty,
  flush périodique de 30 s — Phase 6), pas d'`UPDATE` par kill. Lectures de
  profil servies depuis le **cache** mémoire.
- **Events réseau** : le killfeed ne diffuse qu'aux joueurs du mode concerné ;
  les données synchronisées sont réduites au strict nécessaire.
- **Entités** : aucun objet/ped superflu créé côté serveur ; les joueurs
  réutilisent le ped freemode.
