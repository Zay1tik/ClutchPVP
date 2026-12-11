--[[ clutch_identity — CLIENT.
     Phase 1 : squelette. Le chargement complet du profil (stats, ELO) et sa
     synchro avec le HUD se feront en Phase 2/6. ]]
RegisterNetEvent('clutch:identity:loaded', function(profile)
    if Config.Debug then
        print('[clutch_identity] profil reçu pour ' .. (profile.name or 'inconnu'))
    end
end)
