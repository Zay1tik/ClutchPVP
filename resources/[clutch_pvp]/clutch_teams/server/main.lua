--[[ clutch_teams — SERVEUR (Phase 8). Système de parties (pré-équipes du lobby).
     Un joueur crée une partie, invite d'autres joueurs, en devient le chef.
     Les modes 2v2 / 5v5 lisent la composition de la partie pour la file d'attente.
     Autoritaire serveur. ]]

local parties     = {}  -- [partyId] = { leader = src, members = { src, ... } }
local playerParty = {}  -- [source] = partyId
local invites     = {}  -- [targetSrc] = { partyId, from, token }
local nextId      = 0

local function name(src) return GetPlayerName(src) or 'Joueur' end
local function notify(src, t, m) TriggerClientEvent('clutch:notify', src, t, m) end

local function inMatch(src)
    local ok, r = pcall(function() return exports.clutch_teammatch:isInMatch(src) end)
    return ok and r or false
end

local function removeFrom(members, src)
    for i, m in ipairs(members) do
        if m == src then table.remove(members, i) return end
    end
end

local function broadcast(partyId, t, m)
    local p = parties[partyId]
    if not p then return end
    for _, s in ipairs(p.members) do notify(s, t, m) end
end

--- Composition de l'équipe d'un joueur : ses co-équipiers, ou {lui} si solo.
local function getMembers(src)
    local pid = playerParty[src]
    if pid and parties[pid] then
        local copy = {}
        for _, m in ipairs(parties[pid].members) do copy[#copy + 1] = m end
        return copy
    end
    return { src }
end
exports('getMembers', getMembers)
exports('isInParty', function(source) return playerParty[source] ~= nil end)
exports('isLeader', function(source)
    local pid = playerParty[source]
    return pid ~= nil and parties[pid] and parties[pid].leader == source
end)
exports('getSize', function(source)
    local pid = playerParty[source]
    if pid and parties[pid] then return #parties[pid].members end
    return 1
end)

--- Dissout une partie (ex: après l'entrée en match, les équipes sont figées).
local function disband(partyId)
    local p = parties[partyId]
    if not p then return end
    for _, s in ipairs(p.members) do playerParty[s] = nil end
    parties[partyId] = nil
end
exports('disband', disband)

RegisterCommand('party', function(source, args)
    local src = source
    local sub = (args[1] or ''):lower()

    if sub == 'invite' then
        if inMatch(src) then return notify(src, 'bad', 'Impossible pendant un match.') end
        local target = tonumber(args[2])
        if not target or not GetPlayerName(target) or target == src then
            return notify(src, 'bad', 'Usage : /party invite <id>')
        end
        if playerParty[target] then return notify(src, 'bad', 'Ce joueur est déjà dans une équipe.') end
        if invites[target] then return notify(src, 'bad', 'Ce joueur a déjà une invitation en attente.') end

        local pid = playerParty[src]
        if not pid then
            nextId = nextId + 1
            pid = nextId
            parties[pid] = { leader = src, members = { src } }
            playerParty[src] = pid
        elseif parties[pid].leader ~= src then
            return notify(src, 'bad', 'Seul le chef peut inviter.')
        end
        if #parties[pid].members >= Teams.MaxSize then
            return notify(src, 'bad', 'Équipe pleine (' .. Teams.MaxSize .. ').')
        end

        local token = {}
        invites[target] = { partyId = pid, from = src, token = token }
        notify(src, 'info', 'Invitation envoyée à ' .. name(target))
        notify(target, 'info', name(src) .. ' t\'invite dans son équipe. /party accept ou /party decline')
        SetTimeout(Teams.InviteTimeout * 1000, function()
            if invites[target] and invites[target].token == token then
                invites[target] = nil
                notify(src, 'bad', 'Invitation à ' .. name(target) .. ' expirée.')
            end
        end)

    elseif sub == 'accept' then
        local inv = invites[src]
        if not inv then return notify(src, 'bad', 'Aucune invitation.') end
        invites[src] = nil
        local p = parties[inv.partyId]
        if not p then return notify(src, 'bad', 'Cette équipe n\'existe plus.') end
        if #p.members >= Teams.MaxSize then return notify(src, 'bad', 'Équipe pleine.') end
        p.members[#p.members + 1] = src
        playerParty[src] = inv.partyId
        broadcast(inv.partyId, 'good', name(src) .. ' a rejoint l\'équipe (' .. #p.members .. '/' .. Teams.MaxSize .. ').')

    elseif sub == 'decline' then
        local inv = invites[src]
        if inv then invites[src] = nil; notify(inv.from, 'bad', name(src) .. ' a refusé l\'invitation.') end

    elseif sub == 'leave' then
        local pid = playerParty[src]
        if not pid then return notify(src, 'info', 'Tu n\'es dans aucune équipe.') end
        if inMatch(src) then return notify(src, 'bad', 'Impossible de quitter pendant un match.') end
        local p = parties[pid]
        removeFrom(p.members, src)
        playerParty[src] = nil
        notify(src, 'info', 'Tu as quitté l\'équipe.')
        if #p.members == 0 then
            parties[pid] = nil
        else
            if p.leader == src then p.leader = p.members[1]; notify(p.leader, 'info', 'Tu es le nouveau chef.') end
            broadcast(pid, 'info', name(src) .. ' a quitté l\'équipe.')
        end

    elseif sub == 'kick' then
        local pid = playerParty[src]
        if not pid or parties[pid].leader ~= src then return notify(src, 'bad', 'Seul le chef peut exclure.') end
        local target = tonumber(args[2])
        if not target or playerParty[target] ~= pid or target == src then return notify(src, 'bad', 'Membre introuvable.') end
        if inMatch(src) then return notify(src, 'bad', 'Impossible pendant un match.') end
        removeFrom(parties[pid].members, target)
        playerParty[target] = nil
        notify(target, 'bad', 'Tu as été exclu de l\'équipe.')
        broadcast(pid, 'info', name(target) .. ' a été exclu.')

    elseif sub == 'list' then
        local pid = playerParty[src]
        if not pid then return notify(src, 'info', 'Aucune équipe.') end
        local names = {}
        for _, m in ipairs(parties[pid].members) do
            names[#names + 1] = (m == parties[pid].leader and '★ ' or '') .. name(m)
        end
        notify(src, 'info', 'Équipe : ' .. table.concat(names, ', '))
    else
        notify(src, 'info', '/party invite <id> | accept | decline | leave | kick <id> | list')
    end
end, false)

AddEventHandler('playerDropped', function()
    local src = source
    invites[src] = nil
    for t, inv in pairs(invites) do if inv.from == src then invites[t] = nil end end
    local pid = playerParty[src]
    if pid and parties[pid] then
        local p = parties[pid]
        removeFrom(p.members, src)
        playerParty[src] = nil
        if #p.members == 0 then
            parties[pid] = nil
        elseif p.leader == src then
            p.leader = p.members[1]
        end
    end
end)
