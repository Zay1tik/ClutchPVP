# clutch_teammatch

Moteur générique de match par équipe (utilisé par clutch_2v2 et clutch_5v5).

**Statut :** implémenté en **Phase 8**.

## Rôle
- File d'attente par mode + **répartition équilibrée par ELO** (snake draft).
- **Instances isolées** : chaque match tourne dans son propre *routing bucket* FiveM (aucune interférence entre matchs simultanés).
- Manches (best-of), score d'équipe, détection du gagnant, fin automatique.
- Stats (wins/losses) + historique, gestion des déconnexions (forfait d'équipe).

## Exports serveur
`registerMode(key, cfg)`, `enqueue(src, key)`, `dequeue(src, key)`, `isInMatch(src)`.
