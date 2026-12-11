--[[ clutch_teammatch — SERVEUR (Phase 8, refactor Phase 9).
     PUR EXÉCUTEUR de match par équipe (toute taille, 1v1 inclus). La file
     d'attente et la mise en relation sont gérées par clutch_matchmaking ; ici on
     ne fait QUE lancer et dérouler un match déjà formé :
       - instances ISOLÉES par routing bucket ;
       - manches (best-of), score d'équipe, détection du gagnant, fin auto ;
       - stats + historique, gestion des déconnexions. ]]

local matches     = {}  -- [matchId] = {...}
local playerMatch = {}  -- [source] = matchId
local nextMatch   = 0
local nextBucket  = 100
local freeBuckets = {}

local function notify(src, t, m) TriggerClientEvent('clutch:notify', src, t, m) end

exports('isInMatch', function(source) return playerMatch[source] ~= nil end)

-- ---------- Buckets d'instance ----------
local function allocBucket()
    if #freeBuckets > 0 then return table.remove(freeBuckets) end
    nextBucket = nextBucket + 1
    return nextBucket
end
local function freeBucket(b) freeBuckets[#freeBuckets + 1] = b end

-- ---------- Score d'équipe ----------
local function teamOf(m, src)
    for _, s in ipairs(m.teamA) do if s == src then return 'A' end end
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

    -- Match classé : applique l'ELO (calcul centralisé serveur) AVANT l'historique.
    local deltas = {}
    if m.ranked then
        local ok, d = pcall(function() return exports.clutch_ranked:applyMatch(winners, losers) end)
        if ok and d then deltas = d end
    end
    local function eloB(s) return deltas[s] and deltas[s].before or nil end
    local function eloA(s) return deltas[s] and deltas[s].after or nil end

    for _, s in ipairs(winners) do
        if GetPlayerName(s) then
            exports.clutch_stats:addResult(s, 'wins')
            exports.clutch_stats:recordMatch(s, { mode = m.mode, result = 'win', kills = wScore, deaths = lScore, elo_before = eloB(s), elo_after = eloA(s) })
            TriggerClientEvent('clutch:team:end', s, { win = true, you = wScore, opp = lScore, oppName = 'Ennemis' })
        end
    end
    for _, s in ipairs(losers) do
        if GetPlayerName(s) then
            exports.clutch_stats:addResult(s, 'losses')
            exports.clutch_stats:recordMatch(s, { mode = m.mode, result = 'loss', kills = lScore, deaths = wScore, elo_before = eloB(s), elo_after = eloA(s) })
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
local function resolveTeamDown(matchId, downTeam)
    local m = matches[matchId]
    if not m or m.roundState ~= 'active' then return end
    m.roundState = 'over'
    local winnerTeam = (downTeam == 'A') and 'B' or 'A'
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
end

RegisterNetEvent('clutch:team:death', function()
    local victim = source
    local matchId = playerMatch[victim]
    if not matchId then return end
    local m = matches[matchId]
    if not m or m.roundState ~= 'active' then return end
    m.alive[victim] = false
    local vTeam = teamOf(m, victim)
    local loserTeam = (vTeam == 'A') and m.teamA or m.teamB
    if aliveCount(m, loserTeam) == 0 then resolveTeamDown(matchId, vTeam) end
end)

-- ---------- Démarre un match (équipes déjà formées par le matchmaking) ----------
--- cfg = { mode, rounds, roundDelay, protection, arenas = { {teamA, teamB}... } }
exports('startMatch', function(cfg, teamA, teamB)
    local bucket = allocBucket()
    nextMatch = nextMatch + 1
    local matchId = nextMatch
    local all = {}
    for _, s in ipairs(teamA) do all[#all + 1] = s end
    for _, s in ipairs(teamB) do all[#all + 1] = s end

    matches[matchId] = {
        mode = cfg.mode, teamA = teamA, teamB = teamB, all = all,
        arena = cfg.arenas[math.random(#cfg.arenas)],
        rounds = cfg.rounds, winsNeeded = math.floor(cfg.rounds / 2) + 1,
        roundDelay = cfg.roundDelay or 3, protection = cfg.protection or 3,
        scoreA = 0, scoreB = 0, round = 0, roundState = 'pending',
        bucket = bucket, alive = {}, ranked = cfg.ranked or false,
    }
    for _, s in ipairs(all) do
        playerMatch[s] = matchId
        SetPlayerRoutingBucket(s, bucket)
        TriggerClientEvent('clutch:hud:hide', s)
        notify(s, 'good', 'Match trouvé ! ' .. tostring(cfg.mode):upper() .. ' — bonne chance.')
    end
    startRound(matchId)
    return matchId
end)

-- ---------- Déconnexion pendant un match ----------
AddEventHandler('playerDropped', function()
    local src = source
    local matchId = playerMatch[src]
    if not matchId then return end
    local m = matches[matchId]
    playerMatch[src] = nil
    if not m then return end
    -- Abandon d'un match classé : pénalité ELO robuste (appliquée même hors-ligne).
    if m.ranked then
        local ok, id = pcall(function() return exports.clutch_identity:getIdentifier(src) end)
        if ok and id then pcall(function() exports.clutch_ranked:queueAbandon(id) end) end
    end
    m.alive[src] = false
    if m.roundState == 'active' then
        local vTeam = teamOf(m, src)
        local loserTeam = (vTeam == 'A') and m.teamA or m.teamB
        if aliveCount(m, loserTeam) == 0 then resolveTeamDown(matchId, vTeam) end
    end
end)
