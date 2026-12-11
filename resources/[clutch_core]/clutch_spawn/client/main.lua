--[[ clutch_spawn — CLIENT (Phase 3).
     Utilise la ressource par défaut `spawnmanager` pour faire apparaître le
     joueur au lobby dès sa connexion. Après le spawn, bascule le joueur dans
     l'état « lobby » (clutch_lobby prend alors le relais : zone sécurisée). ]]

-- Déclenché une fois la ressource démarrée côté client.
AddEventHandler('onClientResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    -- Prépare le point de spawn et active le spawn automatique.
    exports.spawnmanager:setAutoSpawnCallback(function()
        exports.spawnmanager:spawnPlayer({
            x = Spawn.Lobby.x, y = Spawn.Lobby.y, z = Spawn.Lobby.z,
            heading = Spawn.Lobby.heading,
            model = Spawn.PedModel,
            skipFade = false,
        }, function()
            -- Callback APRÈS apparition du joueur.
            local ped = PlayerPedId()
            SetEntityHealth(ped, GetEntityMaxHealth(ped))

            -- Fondu caméra propre.
            DoScreenFadeIn(Spawn.FadeDuration)

            -- Entre dans le lobby : clutch_lobby applique la protection.
            TriggerEvent('clutch:lobby:enter')
            -- Informe le serveur de la présence au lobby.
            TriggerServerEvent('clutch:lobby:joined')

            if Config.Debug then
                print('[clutch_spawn] joueur spawn au lobby')
            end
        end)
    end)

    exports.spawnmanager:setAutoSpawn(true)
    exports.spawnmanager:forceRespawn()
end)
