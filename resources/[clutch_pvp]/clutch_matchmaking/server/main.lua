--[[ clutch_matchmaking — SERVEUR (Phase 9). File d'attente et mise en relation.
     Centralise 1v1 / 2v2 / 5v5. Délègue l'exécution (instances, rounds) à
     clutch_teammatch:startMatch. Autoritaire serveur.
     Fonctions : files par mode, groupes (parties), ELO avec fenêtre élargissante,
     annulation, détection des joueurs indisponibles, protection anti-matchs
     fantômes (revérification juste avant le lancement), évolutif selon la population. ]]

local modes  = {}  -- [key] = cfg
local queues = {}  -- [key] = { unit }  ; unit = { members = {src,...}, elo, joinedAt }

local function notify(src, t, m) TriggerClientEvent('clutch:notify', src, t, m) end
local function eloOf(src) return exports.clutch_identity:getField(src, 'elo', 1000) end

--- Enregistrement d'un mode (appelé par clutch_2v2/5v5 ; le 1v1 est interne).
exports('registerMode', function(key, cfg)
    modes[key] = cfg
    queues[key] = queues[key] or {}
end)

-- ---------- Disponibilité d'un joueur ----------
local function isBusy(src)
    local a = pcall(function() return exports.clutch_teammatch:isInMatch(src) end) and exports.clutch_teammatch:isInMatch(src)
    local b = pcall(function() return exports.clutch_ffa:isInFFA(src) end) and exports.clutch_ffa:isInFFA(src)
    local c = pcall(function() return exports.clutch_duel:isInDuel(src) end) and exports.clutch_duel:isInDuel(src)
    return a or b or c or false
end
local function available(src) return GetPlayerName(src) ~= nil and not isBusy(src) end
local function unitAvailable(u)
    for _, s in ipairs(u.members) do if not available(s) then return false end end
    return true
end

--- Fenêtre ELO tolérée en fonction du temps d'attente (élargissante).
local function tolerance(waitSec)
    return math.min(Matchmaking.EloBase + Matchmaking.EloPerSec * waitSec, Matchmaking.EloMax)
end

local function queuedAnywhere(src)
    for _, q in pairs(queues) do
        for _, u in ipairs(q) do
            for _, m in ipairs(u.members) do if m == src then return true end end
        end
    end
    return false
end

local function removeUnit(key, src)
    local q = queues[key]
    if not q then return false end
    for i, u in ipairs(q) do
        for _, m in ipairs(u.members) do
            if m == src then table.remove(q, i); return true end
        end
    end
    return false
end

-- ---------- Enqueue / dequeue ----------
exports('enqueue', function(src, key)
    -- Anti-spam de file (rate limit centralisé, non bloquant si la ressource manque).
    local okRL, allowed = pcall(function() return exports.clutch_security:allow(src, 'cmd:queue') end)
    if okRL and allowed == false then return notify(src, 'bad', 'Trop de requêtes, patiente un instant.') end

    local cfg = modes[key]
    if not cfg then return notify(src, 'bad', 'Mode inconnu : ' .. tostring(key)) end
    if isBusy(src) then return notify(src, 'bad', 'Tu es déjà en match.') end
    if queuedAnywhere(src) then return notify(src, 'info', 'Tu es déjà dans une file.') end

    local members = exports.clutch_teams:getMembers(src)
    if #members > cfg.size then return notify(src, 'bad', 'Équipe trop grande pour le ' .. key .. '.') end
    if #members > 1 and not exports.clutch_teams:isLeader(src) then
        return notify(src, 'bad', 'Seul le chef d\'équipe peut lancer la recherche.')
    end
    for _, m in ipairs(members) do
        if not available(m) then return notify(src, 'bad', 'Un coéquipier est indisponible.') end
    end

    local total = 0
    for _, m in ipairs(members) do total = total + eloOf(m) end
    queues[key][#queues[key] + 1] = { members = members, elo = total / #members, joinedAt = os.time() }
    for _, m in ipairs(members) do notify(m, 'info', 'Recherche ' .. key:upper() .. '... (/cancel pour annuler)') end
end)

local function dequeue(src)
    for key in pairs(queues) do
        if removeUnit(key, src) then notify(src, 'info', 'Recherche annulée.'); return true end
    end
    return false
end
exports('dequeue', function(src) return dequeue(src) end)

-- ---------- Prune : retire les unités avec un joueur devenu indisponible ----------
local function prune(key)
    local q = queues[key]
    for i = #q, 1, -1 do
        if not unitAvailable(q[i]) then
            for _, m in ipairs(q[i].members) do
                if GetPlayerName(m) then notify(m, 'bad', 'Recherche annulée (indisponibilité).') end
            end
            table.remove(q, i)
        end
    end
end

--- Vérifie une dernière fois juste avant de lancer (anti-matchs fantômes).
local function allAvailable(list)
    for _, s in ipairs(list) do if not available(s) then return false end end
    return true
end

-- ---------- Formation 1v1 (paires par ELO) ----------
local function form1v1(key)
    local cfg = modes[key]
    local q = queues[key]
    table.sort(q, function(a, b) return a.elo < b.elo end)
    local i = 1
    while i < #q do
        local a, b = q[i], q[i + 1]
        local tol = tolerance(math.min(os.time() - a.joinedAt, os.time() - b.joinedAt))
        if math.abs(a.elo - b.elo) <= tol then
            local A, B = { a.members[1] }, { b.members[1] }
            if allAvailable(A) and allAvailable(B) then
                removeUnit(key, A[1]); removeUnit(key, B[1])
                exports.clutch_teammatch:startMatch(cfg, A, B)
                table.sort(q, function(x, y) return x.elo < y.elo end)
                i = 1
            else
                prune(key); table.sort(q, function(x, y) return x.elo < y.elo end); i = 1
            end
        else
            i = i + 1
        end
    end
end

-- ---------- Formation équipe (2v2/5v5) ----------
local function formTeam(key)
    local cfg = modes[key]
    local S = cfg.size
    local need = S * 2
    local formed = true
    while formed do
        formed = false
        local q = queues[key]
        -- unités les plus anciennes d'abord (équité)
        table.sort(q, function(a, b) return a.joinedAt < b.joinedAt end)

        -- accumule un pool d'exactement 2*S joueurs
        local pool, count = {}, 0
        for _, u in ipairs(q) do
            if count + #u.members <= need then
                pool[#pool + 1] = u
                count = count + #u.members
                if count == need then break end
            end
        end
        if count < need then break end

        -- fenêtre ELO : écart toléré d'après la plus vieille attente du pool
        local minE, maxE, oldest = math.huge, -math.huge, 0
        for _, u in ipairs(pool) do
            minE = math.min(minE, u.elo); maxE = math.max(maxE, u.elo)
            oldest = math.max(oldest, os.time() - u.joinedAt)
        end
        if (maxE - minE) > tolerance(oldest) then break end  -- attend des joueurs plus proches

        -- répartition : parties entières d'abord, équilibrage ELO
        table.sort(pool, function(a, b)
            if #a.members ~= #b.members then return #a.members > #b.members end
            return a.elo > b.elo
        end)
        local A, B, aC, bC, aE, bE = {}, {}, 0, 0, 0, 0
        local ok = true
        for _, u in ipairs(pool) do
            local canA = aC + #u.members <= S
            local canB = bC + #u.members <= S
            local target
            if canA and canB then target = (aE <= bE) and 'A' or 'B'
            elseif canA then target = 'A'
            elseif canB then target = 'B'
            else ok = false; break end
            if target == 'A' then
                for _, m in ipairs(u.members) do A[#A + 1] = m end
                aC = aC + #u.members; aE = aE + u.elo * #u.members
            else
                for _, m in ipairs(u.members) do B[#B + 1] = m end
                bC = bC + #u.members; bE = bE + u.elo * #u.members
            end
        end

        if ok and aC == S and bC == S and allAvailable(A) and allAvailable(B) then
            for _, u in ipairs(pool) do removeUnit(key, u.members[1]) end
            exports.clutch_teammatch:startMatch(cfg, A, B)
            formed = true
        else
            prune(key)
            break
        end
    end
end

-- ---------- Boucle de mise en relation ----------
CreateThread(function()
    while true do
        Wait((Matchmaking.TickInterval or 2) * 1000)
        for key, q in pairs(queues) do
            if #q > 0 then
                prune(key)
                if modes[key].size == 1 then form1v1(key) else formTeam(key) end
            end
        end
    end
end)

-- ---------- Enregistre le mode 1v1 interne ----------
CreateThread(function()
    modes['1v1'] = Matchmaking.Mode1v1
    queues['1v1'] = {}
end)

-- ---------- Commandes ----------
RegisterCommand('queue', function(source, args)
    local key = (args[1] or ''):lower()
    if modes[key] then exports.clutch_matchmaking:enqueue(source, key)
    else notify(source, 'info', '/queue <1v1|2v2|5v5>  —  /cancel pour annuler') end
end, false)

RegisterCommand('1v1', function(source, args)
    local sub = (args[1] or ''):lower()
    if sub == 'queue' then exports.clutch_matchmaking:enqueue(source, '1v1')
    elseif sub == 'leave' or sub == 'cancel' then dequeue(source)
    else notify(source, 'info', '/1v1 queue | leave') end
end, false)

RegisterCommand('cancel', function(source)
    if not dequeue(source) then notify(source, 'info', 'Tu n\'es dans aucune file.') end
end, false)

AddEventHandler('playerDropped', function()
    for key in pairs(queues) do removeUnit(key, source) end
end)
