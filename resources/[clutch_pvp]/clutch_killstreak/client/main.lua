--[[ clutch_killstreak — CLIENT (Phase 4 + Phase 5).
     Convertit l'annonce serveur en notification NUI (clutch_hud l'affiche). ]]
RegisterNetEvent('clutch:killstreak:announce', function(playerName, label, streak)
    TriggerEvent('clutch:notify', 'streak', ('%s — %s (%d)'):format(playerName, label, streak))
end)
