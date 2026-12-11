--[[ clutch_ffa — SERVEUR (Phase 4 + HUD Phase 5). Orchestrateur, 100% autoritaire.
     Gère : entrée/sortie, détection des morts (rapportée par la victime puis
     VALIDÉE ici), kills/morts, killstreaks, killfeed, scoreboard de session,
     respawn différé, limites de zone, déconnexions, et pousse les données
     réelles au HUD NUI (clutch_hud).
     Anti-triche du rapport de mort : durcissement prévu en Phase 12. ]]

local inFFA   = {}  -- [source] = clé d'arène
local dead    = {}  -- [source] = true entre mort et respawn (anti-doublon)
local sKills  = {}  -- kills de SESSION (scoreboard)
local sDeaths = {}

local function arenaOf(src) return FFA.Arenas[inFFA[src]] end
local function randomSpawn(arena) return arena.spawns[math.random(#arena.spawns)] end

local function playerCount()
    local n = 0
    for _ in pairs(inFFA) do n = n + 1 end
    return n
end

-- ---------- HUD (données réelles poussées au client) ----------
local function pushHud(src)
    if not inFFA[src] then return end
    TriggerClientEvent('clutch:hud:set', src, {
        mode    = 'FFA',
        state   = 'En cours',
        kills   = sKills[src] or 0,
        deaths  = sDeaths[src] or 0,
        kd      = Clutch.kd(sKills[src] or 0, sDeaths[src] or 0),
        streak  = exports.clutch_killstreak:getStreak(src),
        players = playerCount(),
    })
end

local function refreshAllHud()
    for src in pairs(inFFA) do pushHud(src) end
end

-- ---------- Scoreboard de session ----------
local function broadcastScoreboard()
    local list = {}
    for src in pairs(inFFA) do
        list[#list + 1] = {
            name   = GetPlayerName(src) or 'Joueur',
            kills  = sKills[src] or 0,
            deaths = sDeaths[src] or 0,
        }
    end
    table.sort(list, function(a, b) return a.kills > b.kills end)
    for src in pairs(inFFA) do
        TriggerClientEvent('clutch:ffa:scoreboard', src, list)
    end
end

-- ---------- (Re)spawn ----------
local function spawnInArena(src)
    local arena = arenaOf(src)
    if not arena then return end
    dead[src] = nil
    local sp = randomSpawn(arena)
    TriggerClientEvent('clutch:ffa:spawn', src, sp, arena.zone, FFA.SpawnProtection)
    exports.clutch_weapons:giveLoadout(src)
    pushHud(src)
end

-- ---------- Entrée en FFA ----------
RegisterNetEvent('clutch:ffa:join', function(arenaKey)
    local src = source
    if inFFA[src] then return end
    -- Interdit de rejoindre le FFA si un duel 1v1 est en cours.
    local okDuel, inDuel = pcall(function() return exports.clutch_duel:isInDuel(src) end)
    if okDuel and inDuel then
        TriggerClientEvent('clutch:notify', src, 'bad', 'Termine ton duel avant de rejoindre le FFA.')
        return
    end
    local okTm, inTm = pcall(function() return exports.clutch_teammatch:isInMatch(src) end)
    if okTm and inTm then
        TriggerClientEvent('clutch:notify', src, 'bad', 'Termine ton match avant de rejoindre le FFA.')
        return
    end
    if not FFA.Arenas[arenaKey] then arenaKey = FFA.DefaultArena end
    inFFA[src]   = arenaKey
    sKills[src]  = 0
    sDeaths[src] = 0
    TriggerClientEvent('clutch:hud:show', src, {
        mode = 'FFA', state = 'En cours', kills = 0, deaths = 0,
        kd = 0.0, streak = 0, players = playerCount(),
    })
    spawnInArena(src)
    broadcastScoreboard()
    refreshAllHud()
    TriggerClientEvent('clutch:notify', src, 'info', 'Arène : ' .. FFA.Arenas[arenaKey].label)
end)

-- ---------- Sortie → lobby ----------
local function leaveFFA(src)
    if not inFFA[src] then return end
    -- Enregistre la session FFA dans l'historique (mode sans victoire/défaite : result nil).
    exports.clutch_stats:recordMatch(src, {
        mode = 'ffa', result = nil,
        kills = sKills[src] or 0, deaths = sDeaths[src] or 0,
    })
    inFFA[src] = nil; dead[src] = nil; sKills[src] = nil; sDeaths[src] = nil
    TriggerClientEvent('clutch:hud:hide', src)
    TriggerClientEvent('clutch:ffa:returnLobby', src)
    broadcastScoreboard()
    refreshAllHud()
end
RegisterNetEvent('clutch:ffa:leave', function() leaveFFA(source) end)

-- ---------- Mort (signalée par la victime, validée serveur) ----------
RegisterNetEvent('clutch:ffa:death', function(killerId, weaponHash)
    local victim = source
    if not inFFA[victim] or dead[victim] then return end

    -- Assainit l'argument tueur (un client peut envoyer n'importe quoi).
    local okI, kid = pcall(function() return exports.clutch_security:int(killerId, 1) end)
    killerId = (okI and kid) or nil

    -- Contrôle anti-triche centralisé : plausibilité du rapport de mort.
    -- victimOk=false -> rapport ignoré (spam/forge). creditKiller gère le crédit.
    local victimOk, creditKiller = true, true
    local okS, vOk, cK = pcall(function() return exports.clutch_security:deathCheck(victim, killerId, 'ffa') end)
    if okS then victimOk, creditKiller = vOk, cK end
    if not victimOk then return end

    dead[victim] = true

    sDeaths[victim] = (sDeaths[victim] or 0) + 1
    exports.clutch_stats:addDeath(victim)
    exports.clutch_killstreak:reset(victim)

    if creditKiller and killerId and killerId ~= victim and inFFA[killerId] then
        sKills[killerId] = (sKills[killerId] or 0) + 1
        exports.clutch_stats:addKill(killerId)
        exports.clutch_killstreak:addKill(killerId)
        local kName, vName = GetPlayerName(killerId) or 'Joueur', GetPlayerName(victim) or 'Joueur'
        for s in pairs(inFFA) do
            TriggerClientEvent('clutch:ffa:killfeed', s, kName, vName)
        end
        pushHud(killerId)
    end

    pushHud(victim)
    broadcastScoreboard()

    SetTimeout(FFA.RespawnDelay * 1000, function()
        if inFFA[victim] then spawnInArena(victim) end
    end)
end)

-- ---------- Déconnexion ----------
AddEventHandler('playerDropped', function()
    local src = source
    if inFFA[src] then
        inFFA[src] = nil; dead[src] = nil; sKills[src] = nil; sDeaths[src] = nil
        broadcastScoreboard()
        refreshAllHud()
    end
end)

exports('isInFFA', function(source) return inFFA[source] ~= nil end)
