--[[ clutch_teammatch — SERVEUR (Phase 8). Moteur générique de match par équipe.
     Utilisé par clutch_2v2 et clutch_5v5. Fournit :
       - enregistrement d'un mode (taille, manches, arènes) ;
       - file d'attente + répartition ÉQUILIBRÉE par ELO (snake draft) ;
       - instances ISOLÉES par routing bucket (pas d'interférence entre matchs) ;
       - manches, score d'équipe, détection du gagnant, fin automatique ;
       - stats + historique, gestion des déconnexions. ]]

local modes      = {}  -- [key] = { size, rounds, arenas = { {label, teamA={spawns}, teamB={spawns}} } }
local queues     = {}  -- [key] = { unit, ... } ; unit = { members = {src,...}, elo = moyenne }
local matches    = {}  -- [matchId] = {...}
local playerMatch= {}  -- [source] = matchId
local nextMatch  = 0
local nextBucket = 100
local freeBuckets= {}

local function name(src) return GetPlayerName(src) or 'Joueur' end
local function notify(src, t, m) TriggerClientEvent('clutch:notify', src, t, m) end
local function elo(src) return exports.clutch_identity:getField(src, 'elo', 1000) end

exports('isInMatch', function(source) return playerMatch[source] ~= nil end)

--- Un joueur est-il occupé dans un AUTRE mode ?
local function busyElsewhere(src)
    if playerMatch[src] then return true end
    local a = pcall(function() return exports.clutch_ffa:isInFFA(src) end) and exports.clutch_ffa:isInFFA(src)
    local b = pcall(function() return exports.clutch_duel:isInDuel(src) end) and exports.clutch_duel:isInDuel(src)
    return a or b or false
end

-- ---------- Enregistrement d'un mode ----------
exports('registerMode', function(key, cfg)
    modes[key] = cfg
    queues[key] = queues[key] or {}
end)

-- ---------- Buckets d'instance ----------
local function allocBucket()
    if #freeBuckets > 0 then return table.remove(freeBuckets) end
    nextBucket = nextBucket + 1
    return nextBucket
end
local function freeBucket(b) freeBuckets[#freeBuckets + 1] = b end

-- ---------- Score d'équipe vers le HUD ----------
local function teamOf(match, src)
    for _, s in ipairs(match.teamA) do if s == src then return 'A' end end
    return 'B'
end

local function pushScore(matchId)
    local m = matches[matchId]
    if not m then return end
    for _, src in ipairs(m.all) do
        local mine = teamOf(m, src)
        TriggerClientEvent('clutch:team:score', src, {
            round = m.round,
            you   = (mine == 'A') and m.scoreA or m.scoreB,
            opp   = (mine == 'A') and m.scoreB or m.scoreA,
            youName = 'Alliés', oppName = 'Ennemis',
        })
    end
end

local function aliveCount(m, team)
    local n = 0
    for _, s in ipairs(team) do
        if m.alive[s] and GetPlayerName(s) then n = n + 1 end
    end
    return n
end

-- ---------- Manche ----------
local function startRound(matchId)
    local m = matches[matchId]
    if not m then return end
    m.round = m.round + 1
    m.roundState = 'active'
    local arena = m.arena
    for i, src in ipairs(m.teamA) do
        m.alive[src] = true
        TriggerClientEvent('clutch:team:spawn', src, arena.teamA[((i - 1) % #arena.teamA) + 1], m.protection)
        exports.clutch_weapons:giveLoadout(src)
    end
    for i, src in ipairs(m.teamB) do
        m.alive[src] = true
        TriggerClientEvent('clutch:team:spawn', src, arena.teamB[((i - 1) % #arena.teamB) + 1], m.protection)
        exports.clutch_weapons:giveLoadout(src)
    end
    pushScore(matchId)
end

-- ---------- Fin de match ----------
local function endMatch(matchId, winnerTeam)
    local m = matches[matchId]
    if not m then return end
    local winners = (winnerTeam == 'A') and m.teamA or m.teamB
    local losers  = (winnerTeam == 'A') and m.teamB or m.teamA
    local wScore, lScore = m.scoreA, m.scoreB
    if winnerTeam == 'B' then wScore, lScore = m.scoreB, m.scoreA end

    for _, s in ipairs(winners) do
        if GetPlayerName(s) then
            exports.clutch_stats:addResult(s, 'wins')
            exports.clutch_stats:recordMatch(s, { mode = m.mode, result = 'win', kills = wScore, deaths = lScore })
            TriggerClientEvent('clutch:team:end', s, { win = true, you = wScore, opp = lScore, oppName = 'Ennemis' })
        end
    end
    for _, s in ipairs(losers) do
        if GetPlayerName(s) then
            exports.clutch_stats:addResult(s, 'losses')
            exports.clutch_stats:recordMatch(s, { mode = m.mode, result = 'loss', kills = lScore, deaths = wScore })
            TriggerClientEvent('clutch:team:end', s, { win = false, you = lScore, opp = wScore, oppName = 'Alliés' })
        end
    end

    for _, s in ipairs(m.all) do
        if playerMatch[s] == matchId then
            playerMatch[s] = nil
            if GetPlayerName(s) then
                SetPlayerRoutingBucket(s, 0)
                TriggerClientEvent('clutch:team:return', s)
            end
        end
    end
    freeBucket(m.bucket)
    matches[matchId] = nil
end

-- ---------- Résolution de manche (mort) ----------
RegisterNetEvent('clutch:team:death', function()
    local victim = source
    local matchId = playerMatch[victim]
    if not matchId then return end
    local m = matches[matchId]
    if not m or m.roundState ~= 'active' then return end
    m.alive[victim] = false

    local vTeam = teamOf(m, victim)
    local loserTeam = (vTeam == 'A') and m.teamA or m.teamB
    if aliveCount(m, loserTeam) > 0 then return end  -- il reste des coéquipiers

    -- L'équipe adverse gagne la manche.
    m.roundState = 'over'
    local winnerTeam = (vTeam == 'A') and 'B' or 'A'
    if winnerTeam == 'A' then m.scoreA = m.scoreA + 1 else m.scoreB = m.scoreB + 1 end
    pushScore(matchId)

    local wScore = (winnerTeam == 'A') and m.scoreA or m.scoreB
    if wScore >= m.winsNeeded then
        SetTimeout(2000, function() endMatch(matchId, winnerTeam) end)
    else
        SetTimeout(m.roundDelay * 1000, function()
            if matches[matchId] then startRound(matchId) end
        end)
    end
end)

-- ---------- Démarre un match (2 équipes déjà formées) ----------
local function startMatch(key, teamA, teamB)
    local cfg = modes[key]
    local bucket = allocBucket()
    nextMatch = nextMatch + 1
    local matchId = nextMatch
    local all = {}
    for _, s in ipairs(teamA) do all[#all + 1] = s end
    for _, s in ipairs(teamB) do all[#all + 1] = s end

    matches[matchId] = {
        mode = key, teamA = teamA, teamB = teamB, all = all,
        arena = cfg.arenas[math.random(#cfg.arenas)],
        rounds = cfg.rounds, winsNeeded = math.floor(cfg.rounds / 2) + 1,
        roundDelay = cfg.roundDelay or 3, protection = cfg.protection or 3,
        scoreA = 0, scoreB = 0, round = 0, roundState = 'pending',
        bucket = bucket, alive = {},
    }
    for _, s in ipairs(all) do
        playerMatch[s] = matchId
        SetPlayerRoutingBucket(s, bucket)
        TriggerClientEvent('clutch:hud:hide', s)
        notify(s, 'good', 'Match trouvé ! ' .. key:upper() .. ' — bonne chance.')
    end
    startRound(matchId)
end

-- ---------- File d'attente + répartition équilibrée ----------
local function removeUnit(key, src)
    local q = queues[key]
    if not q then return end
    for i, u in ipairs(q) do
        for _, m in ipairs(u.members) do
            if m == src then table.remove(q, i); return true end
        end
    end
    return false
end

--- Snake draft équilibré par ELO sur 2*size solos → 2 équipes.
local function snakeDraft(solos, size)
    table.sort(solos, function(a, b) return a.elo > b.elo end)
    local A, B = {}, {}
    for i = 1, size * 2 do
        local cycle = (i - 1) % 4
        if cycle == 0 or cycle == 3 then A[#A + 1] = solos[i].src else B[#B + 1] = solos[i].src end
    end
    return A, B
end

local function tryForm(key)
    local cfg = modes[key]
    local q = queues[key]
    if not cfg or not q then return end
    local size = cfg.size

    -- 1) Deux équipes complètes (parties de la bonne taille) s'affrontent.
    local full = {}
    for _, u in ipairs(q) do if #u.members == size then full[#full + 1] = u end end
    if #full >= 2 then
        local a, b = full[1], full[2]
        removeUnit(key, a.members[1]); removeUnit(key, b.members[1])
        return startMatch(key, a.members, b.members)
    end

    -- Solos disponibles (unités de 1 joueur).
    local solos = {}
    for _, u in ipairs(q) do if #u.members == 1 then solos[#solos + 1] = { src = u.members[1], elo = u.elo } end end

    -- 2) Une partie complète vs des solos.
    if #full == 1 and #solos >= size then
        local a = full[1]
        table.sort(solos, function(x, y) return x.elo > y.elo end)
        local B = {}
        for i = 1, size do B[#B + 1] = solos[i].src end
        removeUnit(key, a.members[1])
        for _, s in ipairs(B) do removeUnit(key, s) end
        return startMatch(key, a.members, B)
    end

    -- 3) Assez de solos pour deux équipes → snake draft équilibré.
    if #solos >= size * 2 then
        local A, B = snakeDraft(solos, size)
        for _, s in ipairs(A) do removeUnit(key, s) end
        for _, s in ipairs(B) do removeUnit(key, s) end
        return startMatch(key, A, B)
    end
end

--- File d'attente (appelée par clutch_2v2 / clutch_5v5).
exports('enqueue', function(src, key)
    local cfg = modes[key]
    if not cfg then return notify(src, 'bad', 'Mode inconnu.') end
    if busyElsewhere(src) then return notify(src, 'bad', 'Tu es déjà occupé (autre mode).') end

    -- Unité = la partie du joueur (ou lui seul). Seul le chef lance la file.
    local members = exports.clutch_teams:getMembers(src)
    if #members > cfg.size then return notify(src, 'bad', 'Équipe trop grande pour le ' .. key .. '.') end
    if #members > 1 and not exports.clutch_teams:isLeader(src) then
        return notify(src, 'bad', 'Seul le chef d\'équipe peut lancer la recherche.')
    end
    -- Déjà en file ?
    for _, u in ipairs(queues[key]) do
        for _, m in ipairs(u.members) do if m == src then return notify(src, 'info', 'Déjà en file.') end end
    end

    local total = 0
    for _, m in ipairs(members) do total = total + elo(m) end
    queues[key][#queues[key] + 1] = { members = members, elo = total / #members }
    for _, m in ipairs(members) do notify(m, 'info', 'Recherche de match ' .. key:upper() .. '...') end
    tryForm(key)
end)

exports('dequeue', function(src, key)
    if removeUnit(key, src) then notify(src, 'info', 'Recherche annulée.') end
end)

-- ---------- Déconnexion ----------
AddEventHandler('playerDropped', function()
    local src = source
    for key in pairs(queues) do removeUnit(key, src) end
    local matchId = playerMatch[src]
    if not matchId then return end
    local m = matches[matchId]
    playerMatch[src] = nil
    if not m then return end
    m.alive[src] = false
    if m.roundState == 'active' then
        -- Si son équipe n'a plus personne, l'autre gagne la manche/le match.
        local vTeam = teamOf(m, src)
        local loserTeam = (vTeam == 'A') and m.teamA or m.teamB
        if aliveCount(m, loserTeam) == 0 then
            m.roundState = 'over'
            local winnerTeam = (vTeam == 'A') and 'B' or 'A'
            if winnerTeam == 'A' then m.scoreA = m.scoreA + 1 else m.scoreB = m.scoreB + 1 end
            local wScore = (winnerTeam == 'A') and m.scoreA or m.scoreB
            if wScore >= m.winsNeeded then
                endMatch(matchId, winnerTeam)
            else
                pushScore(matchId)
                SetTimeout(m.roundDelay * 1000, function() if matches[matchId] then startRound(matchId) end end)
            end
        end
    end
end)
