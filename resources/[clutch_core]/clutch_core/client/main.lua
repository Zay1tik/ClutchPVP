--[[ clutch_core — point d'entrée CLIENT.
     Rôle en Phase 1 : confirmer le chargement et exposer la version au client.
     Les systèmes de jeu (spawn, HUD, modes) viendront dans leurs ressources. ]]

CreateThread(function()
    if Config.Debug then
        print(('[clutch_core] client chargé — version %s (%s)'):format(CLUTCH.Version, CLUTCH.Codename))
    end
end)

--- Export client : lecture de la version du framework.
exports('getVersion', function()
    return CLUTCH.Version
end)
