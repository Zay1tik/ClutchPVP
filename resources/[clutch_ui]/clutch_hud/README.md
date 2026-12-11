# clutch_hud

HUD compétitif NUI + killfeed + notifications. Thème esports (noir / violet #7C3AED / bleu #2563EB).

**Statut :** implémenté en **Phase 5**. Branché sur les données réelles de clutch_ffa / clutch_killstreak.

## Contenu
- HUD : mode, état, timer de session, kills, morts, K/D, série, joueurs présents. Configurable/désactivable (`config.lua`, commande `/hud`).
- Killfeed (haut-gauche) et notifications (haut-centre), animés.

## Communication Lua → NUI (SendNUIMessage)
`init` {position, enabled} · `hud:show`/`hud:set` {mode,state,kills,deaths,kd,streak,players} · `hud:hide` · `killfeed` {killer,victim} · `notify` {ntype,text}

## Export
`exports.clutch_hud:notify(ntype, text)` — ntype : info | good | bad | streak.
