# Connexion à ton hébergement FiveM — CLUTCH PVP

Comment envoyer les fichiers CLUTCH PVP sur ton serveur hébergé.

## Ce dont tu as besoin (fourni par ton hébergeur)
- Un accès **FTP/SFTP** (hôte, port, identifiant, mot de passe) **ou** un panel
  web (txAdmin / gestionnaire de fichiers).
- Un accès à la **console** du serveur.
- Une **base de données** MySQL/MariaDB (souvent incluse : hôte, nom, user, mdp).

## Option A — Panel (txAdmin / gestionnaire de fichiers)
1. Connecte-toi au panel de ton hébergeur.
2. Va dans le gestionnaire de fichiers, à la racine du serveur (où est `server.cfg`).
3. Envoie (upload) le contenu du dossier `CLUTCH_PVP/`.
4. Importe `database/schema.sql` via l'outil base de données du panel
   (phpMyAdmin / Adminer).
5. Crée `secrets.cfg` depuis `secrets.example.cfg` directement dans le panel,
   remplis-le, puis (re)démarre le serveur.

## Option B — FTP/SFTP (ex: FileZilla)
1. Ouvre FileZilla, entre hôte / identifiant / mot de passe / port.
2. Glisse le contenu de `CLUTCH_PVP/` vers la racine du serveur distant.
3. Importe le schéma SQL (voir INSTALLATION.md, étape 3).
4. Crée et remplis `secrets.cfg` (ne l'uploade jamais depuis une copie publique).
5. Redémarre le serveur depuis la console/panel.

## ⚠️ Sécurité
- N'uploade **jamais** `secrets.cfg` sur un dépôt public ni ne le partage.
- Les dépendances `ox_lib` et `oxmysql` doivent être présentes sur l'hébergeur
  (uploade-les aussi, elles ne sont pas dans le dépôt Git).

## Vérification après upload
Dans la console serveur, au démarrage :
```
[clutch_core][INFO] Démarrage de CLUTCH PVP — framework v0.1.0 (Genesis)
[clutch_core][INFO] Connexion base de données : OK
```
Pas d'erreur rouge = Phase 1 opérationnelle côté serveur.

> Je ne déploierai rien sur ta production sans ton autorisation explicite.
> Donne-moi les accès (ou fais l'upload toi-même avec ce guide) quand tu veux tester.
