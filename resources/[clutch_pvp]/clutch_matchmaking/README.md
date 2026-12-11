# clutch_matchmaking

Matchmaking central : files 1v1 / 2v2 / 5v5, groupes, ELO, anti-ghost, instances.

**Statut :** implémenté en **Phase 9**. Consolide les files amorcées en Phase 8.

## Rôle
- Files par mode, **groupes** (parties clutch_teams), **mise en relation par ELO**
  avec **fenêtre qui s'élargit** avec l'attente (s'adapte à la population).
- **Annulation** (`/cancel`), **détection des joueurs indisponibles** (prune),
  **protection anti-matchs fantômes** (revérification juste avant le lancement).
- Délègue l'exécution (instances, rounds) à `clutch_teammatch:startMatch`.
- Le 1v1 matchmaké = match d'équipe de taille 1 (réutilise le moteur). Le
  `/duel invite` entre amis reste séparé.

## Commandes
`/queue <1v1|2v2|5v5>` · `/cancel` · `/1v1 queue|leave` · (`/2v2`, `/5v5` délèguent ici).

## Exports serveur
`registerMode(key, cfg)`, `enqueue(src, key)`, `dequeue(src)`.

## Paramètres (shared/config.lua)
`TickInterval`, `EloBase`, `EloPerSec`, `EloMax`, `Mode1v1`.
