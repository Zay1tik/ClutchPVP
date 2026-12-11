--[[ clutch_lobby — SERVEUR (Phase 3).
     Suit les joueurs actuellement présents au lobby (pour l'affichage du nombre
     de joueurs, sections 5/15). Expose le compteur et la liste aux autres
     ressources et aux interfaces NUI (Phase 5). ]]

local inLobby = {}  -- [source] = true

RegisterNetEvent('clutch:lobby:joined', function()
    local src = source
    inLobby[src] = true
    -- Diffuse le nombre de joueurs au lobby à tout le monde (le HUD l'utilisera).
    local count = 0
    for _ in pairs(inLobby) do count = count + 1 end
    TriggerClientEvent('clutch:lobby:count', -1, count)
end)

AddEventHandler('playerDropped', function()
    local src = source
    if inLobby[src] then
        inLobby[src] = nil
        local count = 0
        for _ in pairs(inLobby) do count = count + 1 end
        TriggerClientEvent('clutch:lobby:count', -1, count)
    end
end)

--- Export : nombre de joueurs actuellement au lobby.
exports('getCount', function()
    local count = 0
    for _ in pairs(inLobby) do count = count + 1 end
    return count
end)

--- Export : liste des sources présentes au lobby.
exports('getPlayers', function()
    local list = {}
    for src in pairs(inLobby) do list[#list + 1] = src end
    return list
end)
