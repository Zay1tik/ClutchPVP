# Administration — CLUTCH PVP

> Le panel admin complet arrive en **Phase 11**. Ce document décrit le modèle
> de permissions déjà en place.

## Hiérarchie des grades
Du plus faible au plus fort (poids croissant) :
`support < moderator < admin < manager < founder`.

Un grade hérite des droits du grade inférieur (voir `add_principal` dans
`server.cfg`). L'attribution d'un joueur à un grade se fait :
- via ACE dans `secrets.cfg` (`add_principal identifier.license:... group.xxx`),
- et/ou via la base `clutch_players.grade` (câblé en Phase 11).

## Principe de sécurité
- Toute action sensible sera **journalisée** (table `clutch_admin_logs`).
- Le serveur ne fait jamais confiance à un grade envoyé par le client.
- Pas de bannissement automatique sur signal incertain : alertes + revue admin.

## Panel administrateur (Phase 11)
Commande en jeu : **`/admin`** (ouvre le panel NUI si ton grade l'autorise).
Le serveur vérifie le grade à l'ouverture **et** à chaque action — un joueur
sans droits ne verra jamais le panel.

### Ce que permet le panel
- Liste des joueurs connectés (nom, grade, ELO, division, K/D, ping) + recherche.
- Fiche détaillée d'un joueur (identifiant, stats, monnaie, abandons, temps de jeu).
- Téléportation : **TP vers** un joueur / **Ramener** un joueur à soi.
- **Soigner** un joueur.
- **Kick** (avec raison).
- **Ban temporaire** (durée en minutes) / **Ban permanent** (avec raison).
- **Déban** par identifiant (pour un joueur hors-ligne).
- **Gestion des grades** : attribuer un grade (dans la limite du sien).
- **Gestion du classement** : forcer l'ELO d'un joueur (division recalculée).
- **Gestion des récompenses** : créditer de la monnaie.
- **Reset stats** (kills / morts / victoires / défaites).
- **Journal** des dernières actions admin (table `clutch_admin_logs`).

### Grade minimum par action (modifiable dans `clutch_admin/config.lua`)
| Action | Grade min |
|---|---|
| Ouvrir le panel / voir la liste / fiche | Support |
| TP / Ramener / Soigner / Kick | Modérateur |
| Ban temporaire / Forcer ELO / Monnaie / Déban / Lire logs | Administrateur |
| Ban permanent / Attribuer un grade / Reset stats | Responsable |

### Règles de sécurité appliquées
- On ne peut ni bannir, ni changer le grade d'un joueur de grade **égal ou
  supérieur** au sien.
- On ne peut attribuer un grade **≥ au sien** (sauf le Fondateur).
- La téléportation passe par un aller-retour de coordonnées côté serveur
  (un client ne peut pas forger une destination pour téléporter autrui).
- Chaque action est enregistrée dans `clutch_admin_logs`.
