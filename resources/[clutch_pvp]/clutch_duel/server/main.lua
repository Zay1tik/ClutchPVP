--[[ clutch_duel — SERVEUR (Phase 7). Système de duel 1v1 complet, autoritaire.
     Invitation → accept/refus → manches (best-of) → score en direct → gagnant →
     écran de fin → historique → retour lobby. Un joueur = un seul duel à la fois
     (et jamais en duel + FFA). ]]

local duels      = {}  -- [duelId] = { a, b, arena, loadout, scoreA, scoreB, round, roundState }
local playerDuel = {}  -- [source] = duelId
local invites    = {}  -- [targetSrc] = { from, arena, rounds, loadout, token }
local nextId     = 0

local function name(src) return GetPlayerName(src) or 'Joueur' end

--- Un joueur est-il occupé (duel en cours ou FFA) ?
local function isBusy(src)
    if playerDuel[src] then return true end
    local okF, inFfa = pcall(function() return exports.clutch_ffa:isInFFA(src) end)
    if okF and inFfa then return true end
    local okT, inTm = pcall(function() return exports.clutch_teammatch:isInMatch(src) end)
    return okT and inTm or false
end
exports('isInDuel', function(source) return playerDuel[source] ~= nil end)

local function opponentOf(duel, src)
    return (duel.a == src) and duel.b or duel.a
end

-- ---------- Envoi de la barre de score aux deux joueurs ----------
local function pushScore(duel)
    local nameA, nameB = name(duel.a), name(duel.b)
    for _, s in ipairs({ duel.a, duel.b }) do
        TriggerClientEvent('clutch:duel:score', s, {
            round  = duel.round,
            you    = (s == duel.a) and duel.scoreA or duel.scoreB,
            opp    = (s == duel.a) and duel.scoreB or duel.scoreA,
            youName = (s == duel.a) and nameA or nameB,
            oppName = (s == duel.a) and nameB or nameA,
        })
    end
end

-- ---------- Démarre une manche ----------
local function startRound(duelId)
    local duel = duels[duelId]
    if not duel then return end
    duel.round = duel.round + 1
    duel.roundState = 'active'
    local arena = Duel.Arenas[duel.arena]
    for i, s in ipairs({ duel.a, duel.b }) do
        TriggerClientEvent('clutch:duel:spawn', s, arena.spawns[i], Duel.SpawnProtection)
        exports.clutch_weapons:giveLoadout(s, duel.loadout)
    end
    pushScore(duel)
end

-- ---------- Fin du duel ----------
local function endDuel(duelId, winner, reason)
    local duel = duels[duelId]
    if not duel then return end
    local loser = opponentOf(duel, winner)
    local wScore = (winner == duel.a) and duel.scoreA or duel.scoreB
    local lScore = (winner == duel.a) and duel.scoreB or duel.scoreA

    -- Stats persistantes + historique.
    exports.clutch_stats:addResult(winner, 'wins')
    exports.clutch_stats:addResult(loser, 'losses')
    exports.clutch_stats:recordMatch(winner, { mode = 'duel', result = 'win',  kills = wScore, deaths = lScore })
    exports.clutch_stats:recordMatch(loser,  { mode = 'duel', result = 'loss', kills = lScore, deaths = wScore })

    -- Écran de fin.
    TriggerClientEvent('clutch:duel:end', winner, { win = true,  you = wScore, opp = lScore, oppName = name(loser) })
    TriggerClientEvent('clutch:duel:end', loser,  { win = false, you = lScore, opp = wScore, oppName = name(winner), reason = reason })

    -- Libère et renvoie au lobby.
    for _, s in ipairs({ duel.a, duel.b }) do
        playerDuel[s] = nil
        TriggerClientEvent('clutch:duel:return', s)
    end
    duels[duelId] = nil
end

-- ---------- Résolution d'une manche (mort d'un joueur) ----------
RegisterNetEvent('clutch:duel:death', function()
    local victim = source
    local duelId = playerDuel[victim]
    if not duelId then return end
    local duel = duels[duelId]
    if not duel or duel.roundState ~= 'active' then return end
    duel.roundState = 'over'

    local winner = opponentOf(duel, victim)
    if winner == duel.a then duel.scoreA = duel.scoreA + 1 else duel.scoreB = duel.scoreB + 1 end
    pushScore(duel)

    local wScore = (winner == duel.a) and duel.scoreA or duel.scoreB
    local need = math.floor((duel.rounds or Duel.Rounds) / 2) + 1
    if wScore >= need then
        SetTimeout(1500, function() endDuel(duelId, winner, nil) end)
    else
        SetTimeout(Duel.RoundDelay * 1000, function()
            if duels[duelId] then startRound(duelId) end
        end)
    end
end)

-- ---------- Invitation ----------
RegisterCommand('duel', function(source, args)
    local src = source
    local sub = (args[1] or ''):lower()

    if sub == 'invite' then
        -- Anti-spam d'invitations (rate limit centralisé, non bloquant si absent).
        local okRL, allowed = pcall(function() return exports.clutch_security:allow(src, 'cmd:invite') end)
        if okRL and allowed == false then
            return TriggerClientEvent('clutch:notify', src, 'bad', 'Trop d\'invitations envoyées, patiente un instant.')
        end
        local target = tonumber(args[2])
        if not target or not GetPlayerName(target) then
            return TriggerClientEvent('clutch:notify', src, 'bad', 'Joueur introuvable. Usage : /duel invite <id> [arène] [manches]')
        end
        if target == src then
            return TriggerClientEvent('clutch:notify', src, 'bad', 'Tu ne peux pas te défier toi-même.')
        end
        if isBusy(src) then
            return TriggerClientEvent('clutch:notify', src, 'bad', 'Tu es déjà occupé (duel ou FFA).')
        end
        if isBusy(target) or invites[target] then
            return TriggerClientEvent('clutch:notify', src, 'bad', 'Ce joueur est occupé ou a déjà une invitation.')
        end
        local arena = Duel.Arenas[args[3]] and args[3] or Duel.DefaultArena
        local rounds = tonumber(args[4]) or Duel.Rounds
        local loadout = exports.clutch_weapons:getPreferred(src)
        invites[target] = { from = src, arena = arena, rounds = rounds, loadout = loadout }

        TriggerClientEvent('clutch:notify', src, 'info', 'Invitation envoyée à ' .. name(target))
        TriggerClientEvent('clutch:notify', target, 'info',
            name(src) .. ' te défie en 1v1 (' .. Duel.Arenas[arena].label .. '). /duel accept ou /duel decline')

        local token = {}
        invites[target].token = token
        SetTimeout(Duel.InviteTimeout * 1000, function()
            if invites[target] and invites[target].token == token then
                invites[target] = nil
                TriggerClientEvent('clutch:notify', src, 'bad', 'Invitation à ' .. name(target) .. ' expirée.')
            end
        end)

    elseif sub == 'accept' then
        local inv = invites[src]
        if not inv then return TriggerClientEvent('clutch:notify', src, 'bad', 'Aucune invitation en attente.') end
        invites[src] = nil
        local a, b = inv.from, src
        if isBusy(a) or isBusy(b) then
            return TriggerClientEvent('clutch:notify', src, 'bad', 'Un des deux joueurs est devenu indisponible.')
        end
        nextId = nextId + 1
        local duelId = nextId
        duels[duelId] = {
            a = a, b = b, arena = inv.arena, loadout = inv.loadout, rounds = inv.rounds,
            scoreA = 0, scoreB = 0, round = 0, roundState = 'pending',
        }
        playerDuel[a] = duelId
        playerDuel[b] = duelId
        TriggerClientEvent('clutch:hud:hide', a)
        TriggerClientEvent('clutch:hud:hide', b)
        for _, s in ipairs({ a, b }) do
            TriggerClientEvent('clutch:notify', s, 'good', 'Duel lancé ! Best-of ' .. duels[duelId].rounds)
        end
        startRound(duelId)

    elseif sub == 'decline' then
        local inv = invites[src]
        if not inv then return end
        invites[src] = nil
        TriggerClientEvent('clutch:notify', inv.from, 'bad', name(src) .. ' a refusé le duel.')
        TriggerClientEvent('clutch:notify', src, 'info', 'Duel refusé.')

    elseif sub == 'leave' or sub == 'forfeit' then
        local duelId = playerDuel[src]
        if duelId then endDuel(duelId, opponentOf(duels[duelId], src), 'forfait') end
    else
        TriggerClientEvent('clutch:notify', src, 'info', '/duel invite <id> [arène] [manches] | accept | decline | leave')
    end
end, false)

-- ---------- Déconnexion : l'adversaire gagne par forfait ----------
AddEventHandler('playerDropped', function()
    local src = source
    invites[src] = nil
    for t, inv in pairs(invites) do
        if inv.from == src then invites[t] = nil end
    end
    local duelId = playerDuel[src]
    if duelId and duels[duelId] then
        endDuel(duelId, opponentOf(duels[duelId], src), 'forfait (déconnexion)')
    end
end)
