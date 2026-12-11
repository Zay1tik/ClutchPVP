# Checklist de tests — CLUTCH PVP

À faire **avant toute ouverture publique**, idéalement avec 2 comptes (toi + un
ami, ou toi + un second client FiveM). Pour chaque test : **ce que tu fais**,
**ce que tu dois voir**, et **si ça échoue**.

> Règle d'or : si un test échoue, ouvre la **console serveur (F8 côté client,
> ou le terminal du serveur)** et lis la **première erreur rouge**. Le nom de la
> ressource entre crochets te dit où chercher. Ne passe pas au test suivant tant
> que la console crache une erreur au démarrage.

---

## 0. Démarrage (bloquant — à réussir avant tout le reste)
| Test | Action | Attendu | Si échec |
|---|---|---|---|
| Boot propre | Lance le serveur | Console : `Démarrage de CLUTCH PVP — framework v1.0.0 (Genesis)` puis `Connexion base de données : OK`, **aucune ligne rouge** | Voir § dépannage plus bas |
| Ressources chargées | Tape `refresh` puis `ensure` n'est pas nécessaire : regarde la liste au boot | Toutes les `clutch_*` démarrent sans `failed to load` | Une ressource rouge = dépendance manquante (ox_lib / oxmysql pas installés, ou ordre dans `server.cfg`) |
| Base OK | — | `Connexion base de données : OK` | `ÉCHEC` → vérifie `mysql_connection_string` dans `secrets.cfg` |

---

## 1. Lobby & spawn
| Test | Action | Attendu | Si échec |
|---|---|---|---|
| Spawn initial | Connecte-toi | Tu apparais au lobby, écran qui se fond (fade-in) | Pas de spawn → vérifie `clutch_spawn` + `spawnmanager` dans la console |
| Zone sûre | Au lobby, essaie de tirer | **Impossible de tirer**, tu es invincible | Si tu peux tirer → `clutch_lobby` n'a pas pris la main (regarde la console) |
| Compteur | Fais entrer un 2e joueur | Le nombre de joueurs au lobby se met à jour | — |

---

## 2. FFA (mêlée générale)
| Test | Action | Attendu | Si échec |
|---|---|---|---|
| Rejoindre | `/ffa join` (ou `/ffa join sandy`) | Tu es téléporté dans l'arène, armé, protection de spawn quelques secondes | Pas de tp → arène inconnue ? essaie `/ffa join sandy` |
| Kill compté | Fais tuer le joueur B par le joueur A | Killfeed en haut à gauche, +1 kill sur le HUD de A, respawn de B | Pas de kill crédité → voir § sécurité (peut être un flag légitime si spam) |
| K/D | Enchaîne quelques kills/morts | Le HUD affiche kills, morts, K/D, série | HUD figé → `clutch_hud` en erreur ? |
| Zone | Cours loin du centre de l'arène | Message « reviens dans la zone », puis repli automatique si trop loin | — |
| Quitter | `/ffa leave` | Retour au lobby, partie enregistrée dans l'historique | — |

---

## 3. Duel 1v1 (entre amis)
| Test | Action | Attendu | Si échec |
|---|---|---|---|
| Inviter | A tape `/duel invite <idB>` | B reçoit une invitation | « Joueur introuvable » → vérifie l'ID serveur de B (`status` en console) |
| Accepter | B tape `/duel accept` | Les deux sont tp aux spawns opposés, armés | — |
| Manches | Jouez les manches | Barre de score en haut au centre, « Manche X » | — |
| Fin | Atteins le nombre de manches gagnantes | Écran VICTOIRE / DÉFAITE, retour lobby, résultat enregistré | — |
| Forfait | Un joueur se déconnecte en plein duel | L'autre gagne par forfait | — |

---

## 4. 2v2 / 5v5 & matchmaking
| Test | Action | Attendu | Si échec |
|---|---|---|---|
| Party | A `/party invite <idB>`, B `/party accept` | Équipe formée, A est chef | — |
| File | Le chef `/2v2 queue` (ou `/queue 2v2`) | Message « Recherche... » | « Équipe trop grande » → réduis la party |
| Match trouvé | Assez de joueurs en file | Les équipes sont téléportées dans une **instance séparée** (routing bucket), manches lancées | Pas de match → pas assez de joueurs pour remplir le mode |
| Score équipe | Jouez | Barre Alliés / Ennemis, manches | — |
| Fin | Terminez le match | Écran de fin, retour lobby, stats + ELO appliqués (si classé) | — |
| Annuler | En file, `/cancel` | Tu sors de la file | — |

---

## 5. Ranked & ELO
| Test | Action | Attendu | Si échec |
|---|---|---|---|
| Voir son rang | `/rank` | Ton ELO + ta division | — |
| Gain/perte | Termine un match classé (1v1/2v2/5v5) | Notif « Classé : +X / −X ELO », éventuelle promotion/relégation | Pas de notif → `clutch_ranked` non `ensure` ? |
| Classement | `/top` puis `/top season` | Classement général / de la saison | — |
| Abandon | Quitte un match classé en cours | `/rank` montre −30 (pénalité). Si tu t'étais déconnecté : la pénalité s'applique **à la reconnexion** | — |
| Fin de saison (admin) | `/season end` (grade Responsable+) | Récompenses du top distribuées, ELO de saison remis à zéro | « Droits insuffisants » si grade trop bas |

---

## 6. Panel admin
| Test | Action | Attendu | Si échec |
|---|---|---|---|
| Accès | Avec un grade (ex founder), tape `/admin` | Le panel s'ouvre, souris libre | « Accès refusé » → ton compte n'a pas le grade (voir § grades) |
| Refus | Avec un compte **sans grade**, tape `/admin` | « Accès refusé » | Si le panel s'ouvre quand même → problème grave, signale-le |
| Fiche | Sélectionne un joueur → « Fiche détaillée » | Ses stats s'affichent | — |
| Kick | Kick un compte secondaire | Il est expulsé, ligne `kick` dans le journal | — |
| Ban temp | Ban 5 min + raison | Joueur éjecté ; reconnexion refusée avant la fin | — |
| Déban | Saisis son identifiant → « Débannir » | Il peut se reconnecter | — |
| Grade | Change le grade d'un joueur (sous le tien) | Son grade change, il est notifié | « Cible de grade égal ou supérieur » = normal si tu vises quelqu'un ≥ toi |
| Échap | Appuie sur Échap | Le panel se ferme, la souris est rendue au jeu | Souris bloquée → `restart clutch_admin` en console |

---

## 7. Sécurité / anti-triche
| Test | Action | Attendu | Si échec |
|---|---|---|---|
| Jeu normal | Joue une partie FFA normale | **Rien ne casse**, kills/morts comptés normalement | Si des kills légitimes ne comptent pas → les limites de `clutch_security/config.lua` sont trop basses, augmente-les |
| Spam file | Spamme `/queue 2v2` très vite | Au bout de ~12 essais/10 s : « Trop de requêtes » | — |
| Alerte admin | Avec un grade modérateur+, provoque une anomalie (ex via un second compte qui triche) | Alerte `[SÉCURITÉ]` à l'écran + ligne `suspect` dans le journal admin | — |
| Pas d'auto-ban | Laisse des flags s'accumuler | **Personne n'est banni automatiquement** — seulement alerté | Si quelqu'un est auto-banni → ce n'est pas le comportement voulu, signale-le |

---

## 8. HUD / NUI
| Test | Action | Attendu | Si échec |
|---|---|---|---|
| HUD | En FFA/match | Mode, état, timer, kills, morts, K/D, série, joueurs | HUD absent → `clutch_hud` en erreur |
| Killfeed | À chaque kill | Ligne en haut à gauche | — |
| Scoreboard | Maintiens la touche de scoreboard | Liste triée par kills | — |
| Notifications | Déclenche une notif (kill streak, ranked...) | Bulle en haut au centre | — |

---

## Dépannage rapide (console)
- **`Failed to load resource clutch_xxx`** → dépendance manquante : ox_lib /
  oxmysql pas installés, ou une ressource `clutch_*` qui doit démarrer avant.
  Vérifie l'ordre des `ensure` dans `server.cfg`.
- **`oxmysql ... connection`** → `mysql_connection_string` faux dans `secrets.cfg`.
- **`attempt to index nil ... exports.clutch_xxx`** → la ressource `clutch_xxx`
  n'est pas démarrée (`ensure` manquant ou en erreur).
- **Table SQL manquante** → tu as oublié d'appliquer `schema.sql` ou une
  migration (voir INSTALLATION.md § base de données).
