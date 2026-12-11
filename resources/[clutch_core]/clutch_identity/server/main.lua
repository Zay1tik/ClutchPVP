--[[ clutch_identity — SERVEUR (Phase 2 + cache/batch Phase 6).
     Profil persistant complet par joueur + CACHE autoritaire + écritures
     GROUPÉES en base (anti-spam SQL).
     Principe :
       - le cache (profiles) est la vérité en jeu ; lectures instantanées ;
       - les mutations marquent des champs « sales » (dirty) ;
       - un flush périodique, à la déconnexion et à l'arrêt écrit en UNE requête
         par joueur (au lieu d'un UPDATE par kill) ;
       - le temps de jeu s'accumule à chaque flush (robuste aux crashs). ]]

local profiles         = {}  -- [source] = ligne SQL (clutch_players)
local dirty            = {}  -- [source] = { champ = true, ... }
local sessionStart     = {}  -- [source] = os.time() au chargement
local lastPlaytimeSync = {}  -- [source] = dernier os.time() comptabilisé

local function coreLog(level, msg)
    local ok = pcall(function() exports.clutch_core:log(level, msg) end)
    if not ok then print(('[clutch_identity][%s] %s'):format(level:upper(), msg)) end
end

local function getIdentifier(source)
    local wanted = Identity.PrimaryIdentifier
    for _, id in ipairs(GetPlayerIdentifiers(source) or {}) do
        if id:sub(1, #wanted + 1) == (wanted .. ':') then return id end
    end
    return nil
end
exports('getIdentifier', getIdentifier)

local function toPublic(row)
    local pub = {}
    for _, field in ipairs(Identity.PublicFields) do pub[field] = row[field] end
    pub.kd = Clutch.kd(row.kills or 0, row.deaths or 0)
    return pub
end

local function loadOrCreate(identifier, playerName)
    local row = MySQL.single.await('SELECT * FROM clutch_players WHERE identifier = ?', { identifier })
    if not row then
        local newId = MySQL.insert.await(
            'INSERT INTO clutch_players (identifier, name, division) VALUES (?, ?, ?)',
            { identifier, playerName, Identity.DefaultDivision }
        )
        row = MySQL.single.await('SELECT * FROM clutch_players WHERE id = ?', { newId })
        coreLog('info', ('Nouveau profil créé : %s (#%s)'):format(playerName, newId))
    end
    return row
end

-- ---------- Champs modifiables + marquage dirty ----------
local SETTABLE = {
    kills=true, deaths=true, wins=true, losses=true, elo=true,
    division=true, currency=true, grade=true, name=true, playtime=true,
    season_elo=true, season_wins=true, season_losses=true, ranked_abandons=true,
}

local function markDirty(src, field, value)
    local row = profiles[src]
    if not row then return false end
    row[field] = value
    dirty[src] = dirty[src] or {}
    dirty[src][field] = true
    return true
end

--- Écrit en base les champs sales d'un joueur, en UNE requête. Comptabilise
--- aussi le temps de jeu écoulé depuis le dernier flush.
local function flush(src, awaitWrite)
    local row = profiles[src]
    if not row then return end

    -- Accumulation du temps de jeu (robuste : à chaque flush, pas qu'à la déco).
    local now = os.time()
    local last = lastPlaytimeSync[src] or sessionStart[src] or now
    local delta = now - last
    if delta > 0 then
        row.playtime = (row.playtime or 0) + delta
        dirty[src] = dirty[src] or {}
        dirty[src].playtime = true
        lastPlaytimeSync[src] = now
    end

    if not dirty[src] or not next(dirty[src]) then return end

    local sets, params = {}, {}
    for field in pairs(dirty[src]) do
        sets[#sets + 1] = field .. ' = ?'
        params[#params + 1] = row[field]
    end
    sets[#sets + 1] = 'last_seen = NOW()'
    params[#params + 1] = row.id

    local q = 'UPDATE clutch_players SET ' .. table.concat(sets, ', ') .. ' WHERE id = ?'
    if awaitWrite then MySQL.update.await(q, params) else MySQL.update(q, params) end
    dirty[src] = {}
end

local function flushAll(awaitWrite)
    for src in pairs(profiles) do flush(src, awaitWrite) end
end

-- ---------- Ban-check à la connexion ----------
AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
    local src = source
    deferrals.defer()
    Wait(0)
    deferrals.update('CLUTCH PVP — vérification du compte...')

    local identifier = getIdentifier(src)
    if not identifier then
        deferrals.done('Connexion refusée : identifiant « ' .. Identity.PrimaryIdentifier .. ' » introuvable.')
        return
    end

    local ban = MySQL.single.await(
        'SELECT reason, expires_at FROM clutch_bans WHERE identifier = ? AND (expires_at IS NULL OR expires_at > NOW()) ORDER BY id DESC LIMIT 1',
        { identifier }
    )
    if ban then
        local suffix = ban.expires_at and (' (jusqu\'au ' .. tostring(ban.expires_at) .. ')') or ' (permanent)'
        deferrals.done('Vous êtes banni de CLUTCH PVP : ' .. (ban.reason or 'Non spécifié') .. suffix)
        return
    end
    deferrals.done()
end)

-- ---------- Chargement du profil ----------
RegisterNetEvent('clutch:identity:clientReady', function()
    local src = source
    if profiles[src] then
        TriggerClientEvent('clutch:identity:loaded', src, toPublic(profiles[src]))
        return
    end

    local identifier = getIdentifier(src)
    if not identifier then
        coreLog('warn', ('Chargement impossible pour la source %s : pas d\'identifiant'):format(src))
        return
    end

    local playerName = GetPlayerName(src) or Identity.DefaultName
    local row = loadOrCreate(identifier, playerName)
    MySQL.update.await('UPDATE clutch_players SET name = ?, last_seen = NOW() WHERE id = ?', { playerName, row.id })
    row.name = playerName

    profiles[src]         = row
    dirty[src]            = {}
    sessionStart[src]     = os.time()
    lastPlaytimeSync[src] = os.time()

    pcall(function() exports.clutch_permissions:setGrade(src, row.grade) end)
    -- Applique les pénalités ELO d'abandon en attente (subies hors-ligne).
    pcall(function() exports.clutch_ranked:applyPending(src) end)

    TriggerClientEvent('clutch:identity:loaded', src, toPublic(row))
    coreLog('info', ('Profil chargé : %s (ELO %s, grade %s)'):format(playerName, row.elo, row.grade))
end)

-- ---------- Flush périodique (anti-spam SQL) ----------
CreateThread(function()
    local interval = (Identity.FlushInterval or 30) * 1000
    while true do
        Wait(interval)
        flushAll(false)
    end
end)

-- ---------- Déconnexion : persiste puis libère le cache ----------
AddEventHandler('playerDropped', function()
    local src = source
    flush(src, true)  -- await : garantit l'écriture avant de vider le cache
    profiles[src]         = nil
    dirty[src]            = nil
    sessionStart[src]     = nil
    lastPlaytimeSync[src] = nil
end)

-- ---------- Arrêt de la ressource (restart/stop serveur) : tout persister ----------
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    flushAll(true)
end)

-- ---------- Exports ----------
exports('getProfile', function(source) return profiles[source] end)

exports('getField', function(source, field, default)
    local row = profiles[source]
    if not row then return default end
    local v = row[field]
    if v == nil then return default end
    return v
end)

--- Écrit un champ (whitelist) dans le cache + marque dirty (persistance groupée).
exports('setField', function(source, field, value)
    if not SETTABLE[field] then return false end
    return markDirty(source, field, value)
end)

--- Force l'écriture immédiate d'un joueur (ex: après une action admin critique).
exports('flush', function(source) flush(source, false) end)

--- Grade : écriture IMMÉDIATE (action admin, faible fréquence) + cache + permissions.
exports('setGrade', function(source, grade)
    local row = profiles[source]
    if not row then return false end
    row.grade = grade
    MySQL.update('UPDATE clutch_players SET grade = ? WHERE id = ?', { grade, row.id })
    pcall(function() exports.clutch_permissions:setGrade(source, grade) end)
    return true
end)
