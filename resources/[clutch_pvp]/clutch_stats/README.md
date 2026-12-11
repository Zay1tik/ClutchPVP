# clutch_stats

Statistiques persistantes (K/D, victoires, temps) + historique des matchs.

**Statut :** implémenté en **Phase 4**, étendu en **Phase 6** (historique).

Exports serveur : `addKill`, `addDeath`, `addResult('wins'|'losses')`, `getStats`,
`recordMatch(source, {mode,result,kills,deaths,elo_before,elo_after})`,
`getHistory(source, limit)`.

Les écritures de stats passent par le **cache + batch** de clutch_identity (pas d'UPDATE par kill).
