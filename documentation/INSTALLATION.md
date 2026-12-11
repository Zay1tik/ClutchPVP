# Installation — CLUTCH PVP

Guide pas à pas. Suppose que tu as un **hébergement FiveM** avec accès aux
fichiers et à la console (ou un FXServer local pour tester).

## 1. Récupérer les fichiers CLUTCH PVP
Place le contenu du dossier `CLUTCH_PVP/` à la racine de ton serveur (là où se
trouve `server.cfg`).

## 2. Installer les dépendances externes
Elles ne sont **pas** incluses (projets tiers). Télécharge les releases stables :

- **ox_lib** → https://github.com/overextended/ox_lib/releases/latest
  Décompresse et place le contenu dans `resources/[standalone]/ox_lib/`.
- **oxmysql** → https://github.com/overextended/oxmysql/releases/latest
  Décompresse et place le contenu dans `resources/[database]/oxmysql/`.

Après ça, chaque dossier doit contenir un `fxmanifest.lua`.

## 3. Base de données
1. Crée une base MySQL/MariaDB, par exemple `clutch_pvp`.
2. Crée un utilisateur dédié (ex: `clutch`) avec un mot de passe fort et les
   droits sur cette base uniquement.
3. Applique le schéma :
   ```bash
   mysql -u clutch -p clutch_pvp < database/schema.sql
   ```
   (ou importe `database/schema.sql` via phpMyAdmin / Adminer de ton hébergeur).

   `schema.sql` contient déjà **tout** le schéma final : si tu pars d'une base
   vide, tu n'as **pas** besoin des migrations.

   **Mise à jour d'une base existante** (si tu avais appliqué un ancien schéma
   lors d'une phase précédente) : applique les migrations du dossier
   `database/migrations/` **dans l'ordre** :
   ```bash
   mysql -u clutch -p clutch_pvp < database/migrations/001_phase6_history.sql
   mysql -u clutch -p clutch_pvp < database/migrations/002_phase10_ranked.sql
   ```

## 4. Configurer les secrets
```bash
cp secrets.example.cfg secrets.cfg
```
Édite `secrets.cfg` et remplis :
- `sv_licenseKey` — ta clé Cfx.re (https://keymaster.fivem.net).
- `rcon_password` — un mot de passe fort.
- `set mysql_connection_string` — l'accès à ta base (user/mot de passe/host/base).
- `add_principal identifier.license:...` — ton identifiant pour le grade fondateur
  (visible en console avec `status` une fois connecté, ou via clutch_identity).

> `secrets.cfg` ne doit jamais être partagé ni versionné (il est déjà dans `.gitignore`).

> **OneSync** : au-delà de 32 joueurs et pour les instances de match (routing
> buckets des 2v2/5v5), active OneSync dans `server.cfg` : `set onesync on`.
> Règle aussi `sv_maxclients` selon ta machine (commence sous 128).

## 5. Lancer le serveur
Démarre FXServer avec `server.cfg`. **Toutes** les ressources du serveur sont
désormais actives (noyau, modes de jeu, matchmaking, ranked, UI, admin,
sécurité) — l'ordre de démarrage est déjà réglé dans `server.cfg`. Tu n'as rien
à décommenter.

## 6. Vérifier que tout fonctionne
Dans la console serveur, tu dois voir sans erreur :
```
[clutch_core][INFO] Démarrage de CLUTCH PVP — framework v1.0.0 (Genesis)
[clutch_core][INFO] Connexion base de données : OK
```
Si tu vois `Connexion base de données : ÉCHEC`, vérifie
`mysql_connection_string` dans `secrets.cfg`.

## 7. Tester et ouvrir
- Déroule la **checklist de tests** : `documentation/TESTS.md`.
- Mesure la charge et prépare l'ouverture : `documentation/OUVERTURE.md`.
