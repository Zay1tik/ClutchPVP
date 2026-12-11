# clutch_lobby

Lobby central : zone sécurisée, armes désactivées, déplacement libre.

**Statut :** implémenté en **Phase 3** (spawn + protection). Le menu principal et
la téléportation vers les arènes seront ajoutés quand les modes existeront
(Phase 4+ pour le FFA, puis Phase 5 pour le menu NUI).

## Dépendances
`clutch_core`, `clutch_spawn`, `clutch_identity`

## Ce qui marche (Phase 3)
- Le joueur spawn au lobby (via clutch_spawn) puis entre en état « lobby ».
- Zone sécurisée : invincibilité (aucun dégât).
- Armes retirées, tir et roue d'armes désactivés.
- Déplacement libre conservé.
- Côté serveur : compteur des joueurs présents au lobby (export + event `clutch:lobby:count`).

## Exports (client)
- `exports.clutch_lobby:enter()` — entrer en état lobby.
- `exports.clutch_lobby:leave()` — quitter le lobby (appelé par les modes de jeu).
- `exports.clutch_lobby:isInLobby()` — bool.

## Exports (serveur)
- `exports.clutch_lobby:getCount()` — nombre de joueurs au lobby.
- `exports.clutch_lobby:getPlayers()` — liste des sources.
