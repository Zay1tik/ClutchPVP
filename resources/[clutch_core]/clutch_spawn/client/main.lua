--[[ clutch_spawn — CLIENT.
     Phase 1 : squelette documenté. La vraie mécanique (spawnmanager, fondu
     caméra, invincibilité en zone sécurisée) sera implémentée en Phase 3. ]]

-- Référence API officielle : https://docs.fivem.net/docs/resources/spawnmanager/
-- En Phase 3 : setAutoSpawn(true) + spawnPlayer(Spawn.Lobby, ...).

CreateThread(function()
    if Config.Debug then
        print('[clutch_spawn] prêt — spawn lobby défini en ' ..
            ('(%.1f, %.1f, %.1f)'):format(Spawn.Lobby.x, Spawn.Lobby.y, Spawn.Lobby.z))
    end
end)
