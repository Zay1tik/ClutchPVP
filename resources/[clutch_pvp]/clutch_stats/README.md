# clutch_stats

Statistiques persistantes (K/D, victoires, temps) et accès au cache.

**Statut :** implémenté en **Phase 4**. S'appuie sur clutch_identity (profil + écriture base).

Exports serveur : `addKill`, `addDeath`, `addResult('wins'|'losses')`, `getStats`.
