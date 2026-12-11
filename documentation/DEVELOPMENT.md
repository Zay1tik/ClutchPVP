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
| clutch_permissions | `getGrade(source)` | grade d'un joueur (serveur) |
| clutch_permissions | `hasPermission(source, grade)` | contrôle de droits (serveur) |
| clutch_permissions | `setGrade(source, grade)` | attribution en mémoire (serveur) |

## Règles anti-triche (rappel section 19)
- Valider tous les arguments reçus côté serveur (`Clutch.isNumberInRange`, etc.).
- Jamais de calcul de score/ELO côté client.
- Rate limiting sur les events sensibles (Phase 12, `clutch_security`).

## Avant de considérer une fonctionnalité « terminée »
1. Charger la ressource sans erreur console.
2. Tester en jeu (pas seulement lire le code).
3. Vérifier les dépendances.
4. Mettre à jour la doc concernée.
