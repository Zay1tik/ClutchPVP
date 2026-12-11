--[[ clutch_identity — CLIENT (Phase 2).
     Rôle : signaler au serveur que le client est prêt, recevoir le profil « public »
     et le mettre à disposition des autres ressources (HUD, menu...) via un export. ]]

local profile = nil  -- profil public reçu du serveur (lecture seule, affichage)

-- Signale au serveur une fois la session réseau établie.
CreateThread(function()
    while not NetworkIsSessionStarted() do
        Wait(250)
    end
    TriggerServerEvent('clutch:identity:clientReady')
end)

RegisterNetEvent('clutch:identity:loaded', function(data)
    profile = data
    if Config.Debug then
        print(('[clutch_identity] profil reçu : %s (ELO %s, K/D %s)'):format(
            profile.name or '?', profile.elo or '?', profile.kd or '?'))
    end
    -- Notifie les autres ressources côté client (HUD écoutera cet événement en Phase 5).
    TriggerEvent('clutch:identity:clientProfileReady', profile)
end)

--- Export client : lecture du profil public (nil tant que non chargé).
exports('getProfile', function()
    return profile
end)
