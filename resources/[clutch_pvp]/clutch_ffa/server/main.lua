--[[ clutch_ffa — SERVEUR (Phase 4). Orchestrateur du mode, 100% autoritaire.
     Gère : entrée/sortie, détection des morts (rapportées par la victime puis
     VALIDÉES ici), attribution kills/morts, killstreaks, killfeed, scoreboard
     de session, respawn différé, limites de zone, déconnexions.
     Note anti-triche : la mort est signalée par le client de la victime ; le
     durcissement (rate limiting, cohérence) est prévu en Phase 12 (clutch_security). ]]

local inFFA   = {}  -- [source] = clé d'arène
local dead    = {}  -- [source] = true entre la mort et le respawn (anti-doublon)
local sKills  = {}  -- kills de SESSION (scoreboard, repartent de 0 à chaque run)
local sDeaths = {}

local function arenaOf(src) return FFA.Arenas[inFFA[src]] end

local function randomSpawn(arena)
    return arena.spawns[math.random(#arena.spawns)]
end

--- Construit et diffuse le scoreboard de session aux joueurs en FFA.
local function broadcastScoreboard()
    local list = {}
    for src, _ in pairs(inFFA) do
        list[#list + 1] = {
            name   = GetPlayerName(src) or 'Joueur',
            kills  = sKills[src] or 0,
            deaths = sDeaths[src] or 0,
        }
    end
    table.sort(list, function(a, b) return a.kills > b.kills end)
    for src, _ in pairs(inFFA) do
        TriggerClientEvent('clutch:ffa:scoreboard', src, list)
    end
end

--- Fait (re)spawn un joueur dans son arène + lui redonne son loadout.
local function spawnInArena(src)
    local arena = arenaOf(src)
    if not arena then return end
    dead[src] = nil
    local sp = randomSpawn(arena)
    TriggerClientEvent('clutch:ffa:spawn', src, sp, arena.zone, FFA.SpawnProtection)
    exports.clutch_weapons:giveLoadout(src)
end

--- Entrée en FFA.
RegisterNetEvent('clutch:ffa:join', function(arenaKey)
    local src = source
    if inFFA[src] then return end
    if not FFA.Arenas[arenaKey] then arenaKey = FFA.DefaultArena end
    inFFA[src]  = arenaKey
    sKills[src]  = 0
    sDeaths[src] = 0
    spawnInArena(src)
    broadcastScoreboard()
    TriggerClientEvent('chat:addMessage', src, { args = { '^5CLUTCH FFA', 'Tu as rejoint ' .. FFA.Arenas[arenaKey].label .. ' — /ffa leave pour revenir au lobby.' } })
end)

--- Sortie du FFA → retour lobby.
local function leaveFFA(src)
    if not inFFA[src] then return end
    inFFA[src]  = nil
    dead[src]   = nil
    sKills[src]  = nil
    sDeaths[src] = nil
    TriggerClientEvent('clutch:ffa:returnLobby', src)
    broadcastScoreboard()
end

RegisterNetEvent('clutch:ffa:leave', function()
    leaveFFA(source)
end)

--- Mort signalée par la VICTIME (source). killerId = id serveur du tueur ou nil.
RegisterNetEvent('clutch:ffa:death', function(killerId, weaponHash)
    local victim = source
    if not inFFA[victim] or dead[victim] then return end  -- pas en FFA ou déjà mort
    dead[victim] = true

    sDeaths[victim] = (sDeaths[victim] or 0) + 1
    exports.clutch_stats:addDeath(victim)
    exports.clutch_killstreak:reset(victim)

    -- Validation du tueur : doit être un AUTRE joueur, lui aussi en FFA.
    if killerId and killerId ~= victim and inFFA[killerId] then
        sKills[killerId] = (sKills[killerId] or 0) + 1
        exports.clutch_stats:addKill(killerId)
        exports.clutch_killstreak:addKill(killerId)
        -- Killfeed vers tous les joueurs en FFA.
        local kName, vName = GetPlayerName(killerId) or 'Joueur', GetPlayerName(victim) or 'Joueur'
        for s, _ in pairs(inFFA) do
            TriggerClientEvent('clutch:ffa:killfeed', s, kName, vName)
        end
    end

    broadcastScoreboard()

    -- Respawn différé (si le joueur est toujours en FFA au bout du délai).
    SetTimeout(FFA.RespawnDelay * 1000, function()
        if inFFA[victim] then spawnInArena(victim) end
    end)
end)

--- Déconnexion : nettoyage propre.
AddEventHandler('playerDropped', function()
    local src = source
    if inFFA[src] then
        inFFA[src] = nil; dead[src] = nil; sKills[src] = nil; sDeaths[src] = nil
        broadcastScoreboard()
    end
end)

--- Export : un joueur est-il en FFA ? (utile aux autres modes / sécurité)
exports('isInFFA', function(source) return inFFA[source] ~= nil end)
