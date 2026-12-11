--[[ clutch_security — couche anti-triche SERVEUR (section 19).
     Expose des helpers appelés par les autres ressources :
       - allow(src, key)        : rate limiting (fenêtre glissante)
       - flag(src, reason, det) : signalement + journal + alerte admin (jamais de ban)
       - int/num/str/oneOf      : validation/assainissement d'arguments
       - deathCheck(v, k)       : plausibilité d'un rapport de mort
     Principe : on ne fait confiance à AUCUN argument venu du client. ]]

local L = exports.clutch_logs
local P = exports.clutch_permissions

-- ---------- Rate limiting (fenêtre glissante par joueur + clé) ----------
-- hits[src][key] = { timestamps... } élagués à chaque appel.
local hits = {}

local function limitFor(key)
    return Security.Limits[key] or Security.Limits['generic']
end

--- @return boolean autorisé ? (false = quota dépassé sur la fenêtre)
local function allow(src, key)
    local lim = limitFor(key)
    local now = GetGameTimer()
    hits[src] = hits[src] or {}
    local arr = hits[src][key]
    if not arr then arr = {}; hits[src][key] = arr end

    -- Élague les horodatages hors fenêtre.
    local cutoff = now - lim.window
    local kept = {}
    for i = 1, #arr do if arr[i] > cutoff then kept[#kept + 1] = arr[i] end end
    hits[src][key] = kept

    if #kept >= lim.max then return false end
    kept[#kept + 1] = now
    return true
end
exports('allow', allow)

-- ---------- Signalements / alertes (revue humaine, aucun ban auto) ----------
local flags = {}        -- flags[src] = { timestamps... }
local lastAlert = {}    -- lastAlert[src] = tick

local function alertAdmins(text)
    for _, sid in ipairs(GetPlayers()) do
        local s = tonumber(sid)
        local ok, has = pcall(function() return P:hasPermission(s, Security.AlertGrade) end)
        if ok and has then
            TriggerClientEvent('clutch:notify', s, 'bad', '[SÉCURITÉ] ' .. text)
        end
    end
end

--- Signale un comportement suspect. Journalise toujours ; alerte si récurrent.
local function flag(src, reason, detail)
    local now = GetGameTimer()
    flags[src] = flags[src] or {}
    local cutoff = now - Security.FlagWindow
    local kept = {}
    for i = 1, #flags[src] do if flags[src][i] > cutoff then kept[#kept + 1] = flags[src][i] end end
    kept[#kept + 1] = now
    flags[src] = kept

    local name = GetPlayerName(src) or ('src:' .. tostring(src))
    local ident
    local ok, id = pcall(function() return exports.clutch_identity:getIdentifier(src) end)
    if ok then ident = id end

    -- Journal systématique (table clutch_admin_logs, action 'suspect').
    pcall(function() L:record(ident or ('src:' .. src), 'suspect', ident, ('%s | %s'):format(reason or '?', detail or '')) end)

    -- Alerte in-game aux admins, anti-spam, renforcée au-delà du seuil.
    if (now - (lastAlert[src] or 0)) > Security.AlertCooldown then
        lastAlert[src] = now
        local strong = #kept >= Security.AlertThreshold
        alertAdmins(('%s%s : %s (%dx)'):format(strong and 'RÉCURRENT — ' or '', name, reason or 'anormal', #kept))
    end
    return #kept
end
exports('flag', flag)

-- Nombre de flags récents (pour le panel, plus tard).
exports('flagCount', function(src)
    local arr = flags[src]
    if not arr then return 0 end
    local cutoff = GetGameTimer() - Security.FlagWindow
    local n = 0
    for i = 1, #arr do if arr[i] > cutoff then n = n + 1 end end
    return n
end)

-- ---------- Validation / assainissement d'arguments ----------
local function toInt(v, min, max)
    v = tonumber(v)
    if not v then return nil end
    v = math.floor(v)
    if min and v < min then return nil end
    if max and v > max then return nil end
    return v
end
exports('int', toInt)

exports('num', function(v, min, max)
    v = tonumber(v)
    if not v then return nil end
    if min and v < min then return nil end
    if max and v > max then return nil end
    return v
end)

exports('str', function(v, maxLen)
    if type(v) ~= 'string' then return nil end
    maxLen = maxLen or 255
    if #v > maxLen then return v:sub(1, maxLen) end
    return v
end)

exports('oneOf', function(v, allowed)
    if type(allowed) ~= 'table' then return nil end
    for _, a in ipairs(allowed) do if a == v then return v end end
    return nil
end)

-- ---------- Plausibilité d'un rapport de mort ----------
--- @param victim number source de la victime (celle qui signale sa mort)
--- @param killer number|nil source déclaré du tueur
--- @return boolean victimOk, boolean creditKiller
--- victimOk=false => rapport ignoré (spam/forge). creditKiller=false => mort
--- comptée mais kill NON crédité (tueur douteux ou cadence impossible).
local function deathCheck(victim, killer, key)
    key = key or 'ffa'
    -- La victime doit exister et ne pas spammer les morts.
    if not GetPlayerName(victim) then return false, false end
    if not allow(victim, key .. ':death') then
        flag(victim, 'morts anormalement fréquentes', key)
        return false, false
    end
    -- Tueur : optionnel. S'il est déclaré, il doit être un autre joueur connecté
    -- et ne pas enchaîner les kills à une cadence impossible.
    local creditKiller = false
    if killer then
        if killer == victim then
            flag(victim, 'auto-kill déclaré', key)
        elseif GetPlayerName(killer) then
            if allow(killer, key .. ':kill') then
                creditKiller = true
            else
                flag(killer, 'kills anormalement rapides', key)
            end
        else
            flag(victim, 'tueur inexistant déclaré', tostring(killer))
        end
    end
    return true, creditKiller
end
exports('deathCheck', deathCheck)

-- ---------- Nettoyage à la déconnexion ----------
AddEventHandler('playerDropped', function()
    local src = source
    hits[src] = nil; flags[src] = nil; lastAlert[src] = nil
end)
