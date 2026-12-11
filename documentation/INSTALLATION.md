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

   **Mise à jour d'une base existante** (si tu avais déjà appliqué un ancien schéma) :
   applique les migrations du dossier `database/migrations/` dans l'ordre, ex :
   ```bash
   mysql -u clutch -p clutch_pvp < database/migrations/001_phase6_history.sql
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

## 5. Lancer le serveur
Démarre FXServer avec `server.cfg`. En Phase 1, seules les ressources du noyau
sont activées (`clutch_core`, `clutch_permissions`, `clutch_identity`,
`clutch_spawn`). Les modes de jeu sont commentés et s'activeront à leur phase.

## 6. Vérifier que tout fonctionne
Dans la console serveur, tu dois voir sans erreur :
```
[clutch_core][INFO] Démarrage de CLUTCH PVP — framework v0.1.0 (Genesis)
[clutch_core][INFO] Connexion base de données : OK
```
Si tu vois `Connexion base de données : ÉCHEC`, vérifie
`mysql_connection_string` dans `secrets.cfg`.
