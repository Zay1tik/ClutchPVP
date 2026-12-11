# Profilage & ouverture publique — CLUTCH PVP

Cette page sert à **mesurer la charge réelle** du serveur et à **vérifier qu'il
est prêt** avant d'ouvrir les slots au public.

---

## 1. Mesurer la performance (outils FiveM intégrés)

### resmon — le moniteur de ressources (le plus simple)
Dans la console **client** (touche **F8**), tape :
```
resmon
```
Un tableau s'affiche en jeu. La colonne qui compte est **`ms`** (temps CPU par
frame d'une ressource). Lecture :
- **< 0.5 ms** au repos : parfait.
- **0.5 – 1 ms** : correct.
- **> 1 ms en continu** : à surveiller — ouvre la ressource concernée et cherche
  une boucle trop rapide (un `Wait` trop court) ou un calcul répété.
- Un pic ponctuel pendant une action (spawn, fin de match) est normal.

Fais `resmon` **côté client** (charge ressentie par le joueur) **et** côté
serveur (`resmon` dans le terminal serveur, charge serveur).

### profiler — l'analyse fine (pour traquer un coupable)
Si une ressource dépasse régulièrement 1 ms, enregistre quelques frames :
```
profiler record 500        # enregistre 500 frames
profiler view              # ouvre le résultat dans le navigateur (lien affiché)
```
Le graphique « flamegraph » montre **quelle fonction** prend le temps. On vise à
réduire les barres les plus larges.

### txAdmin (si ton hébergeur le fournit)
Le dashboard txAdmin montre l'usage **CPU / RAM / joueurs** dans le temps.
Surveille surtout que la **RAM ne monte pas sans jamais redescendre** (fuite).

---

## 2. Test de montée en charge (avant le public)
Tu ne peux pas simuler 128 vrais joueurs facilement, mais tu peux :
1. Faire venir **le plus d'amis possible** en même temps et lancer plusieurs
   modes en parallèle (FFA + un 2v2 + un duel).
2. Pendant ce temps, garder **`resmon` ouvert** côté serveur et vérifier que la
   charge totale reste raisonnable (le serveur vise **< 5 ms/frame** global avec
   du monde).
3. Surveiller la **console serveur** : aucune erreur rouge ne doit apparaître
   pendant le jeu (pas seulement au boot).

> Repères de charge attendus (d'après l'architecture) : les boucles client ne
> travaillent que pour les joueurs **réellement en jeu** (FFA/match), l'écriture
> SQL est **groupée toutes les 30 s** et non à chaque kill, et l'affichage est
> **piloté par événements**. Si une ressource explose en charge, c'est
> probablement un `Wait` trop court introduit par erreur — compare avec
> `documentation/SECURITE.md` § optimisation.

---

## 3. Checklist d'ouverture publique

### Infrastructure
- [ ] Clé **Cfx.re** valide dans `secrets.cfg` (`sv_licenseKey`).
- [ ] **`sv_maxclients`** réglé dans `server.cfg` selon ce que ta machine encaisse
      (commence **sous** 128, ex 32 ou 64, et augmente en observant `resmon`).
- [ ] **OneSync** activé (obligatoire au-delà de 32 joueurs et pour les routing
      buckets des matchs) : `set onesync on` dans `server.cfg`.
- [ ] **RCON** : mot de passe fort, ou désactivé si tu ne t'en sers pas.
- [ ] **Sauvegardes** de la base de données automatiques programmées.

### Base de données
- [ ] `schema.sql` appliqué, **et** toutes les migrations dans l'ordre
      (`001_phase6_history.sql`, `002_phase10_ranked.sql`).
- [ ] Utilisateur SQL dédié avec droits **sur cette base uniquement**.
- [ ] Un test de connexion : la console affiche `Connexion base de données : OK`.

### Sécurité
- [ ] **Aucun secret** dans le dépôt / les fichiers clients (`secrets.cfg` est
      dans `.gitignore`).
- [ ] Ton compte **fondateur** configuré (ACE dans `secrets.cfg` et/ou
      `clutch_players.grade`), et testé avec `/admin`.
- [ ] `clutch_security` démarre sans erreur ; une anomalie **alerte** les admins
      sans bannir automatiquement.
- [ ] Tu as **au moins un modérateur** en ligne aux heures d'ouverture pour
      traiter les alertes.

### Gameplay (tous les tests de TESTS.md passent)
- [ ] Lobby, FFA, 1v1, 2v2/5v5, matchmaking, ranked, admin, HUD : **verts**.
- [ ] Les stats et l'ELO se **persistent** (déconnecte-toi, reconnecte-toi,
      vérifie que tes chiffres sont conservés).
- [ ] Les écrans de fin et notifications s'affichent correctement.

### Communication
- [ ] Règles du serveur écrites et accessibles.
- [ ] Un moyen pour les joueurs de **signaler un bug / un tricheur** (Discord…).
- [ ] Message d'accueil / description du serveur à jour.

---

## 4. Le jour de l'ouverture
1. Ouvre **progressivement** : commence avec un `sv_maxclients` modeste, observe
   `resmon` serveur avec du monde réel, puis augmente.
2. Garde la **console serveur** ouverte en permanence la première soirée.
3. Si une ressource part en vrille : `restart clutch_xxx` en console la relance
   **sans couper le serveur** — note l'incident et regarde le profiler ensuite.
4. Après la soirée : vérifie les **logs admin** (`clutch_admin_logs`) et les
   flags de sécurité pour voir s'il y a eu des comportements suspects.
