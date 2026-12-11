--[[ clutch_killstreak — CLIENT (Phase 4).
     Affiche l'annonce de killstreak. Version native (notification) en Phase 4 ;
     effets visuels/sonores NUI viendront avec les interfaces (Phase 5). ]]

RegisterNetEvent('clutch:killstreak:announce', function(playerName, label, streak)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(('~p~%s~s~ — %s (%d)'):format(playerName, label, streak))
    EndTextCommandThefeedPostTicker(false, true)
end)
