--[[ clutch_admin — SERVEUR (autoritaire, section 18).
     TOUTE action re-vérifie le grade de l'auteur via clutch_permissions.
     Le grade/poids envoyé au NUI ne sert QU'À l'affichage des boutons : il
     n'autorise rien. On ne fait JAMAIS confiance à une valeur venue du client. ]]

local P = exports.clutch_permissions
local I = exports.clutch_identity
local L = exports.clutch_logs

-- ---------- Helpers ----------
local function can(src, action)
    local need = Admin.Perms[action]
    if not need then return false end
    return P:hasPermission(src, need)
end

local function identOf(src)
    local ok, id = pcall(function() return I:getIdentifier(src) end)
    return ok and id or ('src:' .. tostring(src))
end

local function profileOf(src)
    local ok, p = pcall(function() return I:getProfile(src) end)
    return ok and p or nil
end

local function logAction(src, action, targetIdent, detail)
    pcall(function() L:record(identOf(src), action, targetIdent, detail) end)
end

local function notify(src, ntype, text)
    TriggerClientEvent('clutch:notify', src, ntype or 'info', text or '')
end

-- Cible valide + en ligne ? Renvoie l'id (number) ou nil.
local function onlineTarget(id)
    id = tonumber(id)
    if not id or not GetPlayerName(id) then return nil end
    return id
end

-- ---------- Construction des données du panel ----------
local function playerRow(src)
    local p = profileOf(src) or {}
    local grade = P:getGrade(src)
    return {
        id       = src,
        name     = GetPlayerName(src) or ('Joueur ' .. src),
        grade    = grade,
        gradeLbl = P:getLabel(grade),
        weight   = P:getWeight(grade),
        elo      = p.elo or 0,
        division = p.division or '—',
        kills    = p.kills or 0,
        deaths   = p.deaths or 0,
        kd       = Clutch.kd(p.kills or 0, p.deaths or 0),
        ping     = GetPlayerPing(src) or 0,
    }
end

local function buildPlayers()
    local list = {}
    for _, sid in ipairs(GetPlayers()) do
        list[#list + 1] = playerRow(tonumber(sid))
    end
    table.sort(list, function(a, b) return a.weight > b.weight end)
    return list
end

-- Poids requis par action (pour que le NUI masque les boutons interdits).
local function permWeights()
    local w = {}
    for action, grade in pairs(Admin.Perms) do w[action] = P:getWeight(grade) end
    return w
end

local function pushData(src)
    local logs = can(src, 'logs') and (L:recent(Admin.LogLimit)) or {}
    TriggerClientEvent('clutch:admin:data', src, { players = buildPlayers(), logs = logs })
end

-- ---------- Ouverture du panel ----------
RegisterNetEvent('clutch:admin:request', function()
    local src = source
    if not can(src, 'open') then
        notify(src, 'bad', 'Accès refusé : droits insuffisants.')
        return
    end
    TriggerClientEvent('clutch:admin:open', src, {
        grade   = P:getGrade(src),
        weight  = P:getWeightOf(src),
        perms   = permWeights(),
        grades  = Admin.AssignableGrades,
        players = buildPlayers(),
        logs    = can(src, 'logs') and L:recent(Admin.LogLimit) or {},
    })
end)

-- ---------- Téléportation (aller-retour de coords, anti-forge) ----------
-- pendingTp[provider] = receiver. Seul un provider attendu est accepté, et on
-- ignore tout id de destination envoyé par le client (on utilise le stocké).
local pendingTp = {}

local function startTp(src, provider, receiver)
    pendingTp[provider] = receiver
    SetTimeout(5000, function() pendingTp[provider] = nil end)
    TriggerClientEvent('clutch:admin:reqcoords', provider)
end

RegisterNetEvent('clutch:admin:coords', function(coords)
    local provider = source
    local receiver = pendingTp[provider]
    pendingTp[provider] = nil
    if not receiver or not GetPlayerName(receiver) then return end
    if type(coords) ~= 'vector3' and type(coords) ~= 'table' then return end
    TriggerClientEvent('clutch:admin:goto', receiver, coords)
end)

-- ---------- Dispatcher d'actions ----------
RegisterNetEvent('clutch:admin:action', function(payload)
    local src = source
    if type(payload) ~= 'table' or type(payload.type) ~= 'string' then return end
    local t = payload.type

    -- Rafraîchir la liste.
    if t == 'refresh' then
        if not can(src, 'open') then return end
        pushData(src)
        return
    end

    -- Fiche joueur détaillée.
    if t == 'info' then
        if not can(src, 'info') then notify(src, 'bad', 'Droits insuffisants.') return end
        local id = onlineTarget(payload.id); if not id then return end
        local p = profileOf(id) or {}
        TriggerClientEvent('clutch:admin:info', src, {
            id = id, name = GetPlayerName(id), identifier = identOf(id),
            grade = P:getLabel(P:getGrade(id)),
            elo = p.elo or 0, season_elo = p.season_elo or 0, division = p.division or '—',
            kills = p.kills or 0, deaths = p.deaths or 0,
            kd = Clutch.kd(p.kills or 0, p.deaths or 0),
            wins = p.wins or 0, losses = p.losses or 0,
            currency = p.currency or 0, playtime = p.playtime or 0,
            ranked_abandons = p.ranked_abandons or 0,
        })
        return
    end

    -- Téléportation.
    if t == 'tp' or t == 'bring' then
        if not can(src, 'teleport') then notify(src, 'bad', 'Droits insuffisants.') return end
        local id = onlineTarget(payload.id); if not id then notify(src, 'bad', 'Joueur introuvable.') return end
        if id == src then notify(src, 'info', 'Inutile sur vous-même.') return end
        if t == 'tp' then startTp(src, id, src)      -- la cible fournit ses coords -> l'admin
        else                startTp(src, src, id) end -- l'admin fournit ses coords -> la cible
        logAction(src, t, identOf(id), GetPlayerName(id))
        notify(src, 'info', (t == 'tp' and 'Téléportation vers ' or 'Rapatriement de ') .. (GetPlayerName(id) or id))
        return
    end

    -- Soin.
    if t == 'heal' then
        if not can(src, 'heal') then notify(src, 'bad', 'Droits insuffisants.') return end
        local id = onlineTarget(payload.id); if not id then return end
        TriggerClientEvent('clutch:admin:heal', id)
        logAction(src, 'heal', identOf(id), GetPlayerName(id))
        notify(src, 'good', (GetPlayerName(id) or id) .. ' soigné.')
        return
    end

    -- Kick.
    if t == 'kick' then
        if not can(src, 'kick') then notify(src, 'bad', 'Droits insuffisants.') return end
        local id = onlineTarget(payload.id); if not id then return end
        local reason = tostring(payload.reason or 'Expulsé par un administrateur'):sub(1, 200)
        logAction(src, 'kick', identOf(id), reason)
        DropPlayer(id, 'CLUTCH PVP — ' .. reason)
        notify(src, 'good', (GetPlayerName(id) or id) .. ' expulsé.')
        return
    end

    -- Ban (temporaire ou permanent), cible EN LIGNE.
    if t == 'banTemp' or t == 'banPerm' then
        local perm = (t == 'banPerm')
        if not can(src, t) then notify(src, 'bad', 'Droits insuffisants.') return end
        local id = onlineTarget(payload.id); if not id then notify(src, 'bad', 'Joueur introuvable.') return end
        -- On ne bannit pas quelqu'un d'un grade >= au sien.
        if P:getWeight(P:getGrade(id)) >= P:getWeightOf(src) then
            notify(src, 'bad', 'Cible de grade égal ou supérieur : action refusée.'); return
        end
        local reason = tostring(payload.reason or 'Non spécifié'):sub(1, 200)
        local ident = identOf(id)
        local admin = identOf(src)
        if perm then
            MySQL.insert('INSERT INTO clutch_bans (identifier, reason, banned_by, expires_at) VALUES (?, ?, ?, NULL)',
                { ident, reason, admin })
            logAction(src, 'ban_perm', ident, reason)
        else
            local mins = math.floor(tonumber(payload.minutes) or 0)
            if mins < 1 then mins = 60 end
            if mins > Admin.MaxBanMinutes then mins = Admin.MaxBanMinutes end
            MySQL.insert('INSERT INTO clutch_bans (identifier, reason, banned_by, expires_at) VALUES (?, ?, ?, DATE_ADD(NOW(), INTERVAL ? MINUTE))',
                { ident, reason, admin, mins })
            logAction(src, 'ban_temp', ident, ('%d min — %s'):format(mins, reason))
        end
        DropPlayer(id, 'CLUTCH PVP — Banni : ' .. reason)
        notify(src, 'good', (GetPlayerName(id) or ident) .. (perm and ' banni définitivement.' or ' banni temporairement.'))
        return
    end

    -- Déban par identifiant (cible hors-ligne en général).
    if t == 'unban' then
        if not can(src, 'unban') then notify(src, 'bad', 'Droits insuffisants.') return end
        local ident = tostring(payload.identifier or ''):sub(1, 64)
        if ident == '' then notify(src, 'bad', 'Identifiant vide.') return end
        local affected = MySQL.update.await('DELETE FROM clutch_bans WHERE identifier = ?', { ident })
        logAction(src, 'unban', ident, (affected or 0) .. ' ban(s) levé(s)')
        notify(src, (affected and affected > 0) and 'good' or 'info',
            (affected and affected > 0) and ('Déban : ' .. ident) or 'Aucun ban actif pour cet identifiant.')
        pushData(src)
        return
    end

    -- Attribution de grade (gestion des grades).
    if t == 'setGrade' then
        if not can(src, 'setGrade') then notify(src, 'bad', 'Droits insuffisants.') return end
        local id = onlineTarget(payload.id); if not id then notify(src, 'bad', 'Joueur introuvable.') return end
        local newGrade = tostring(payload.grade or '')
        local valid = false
        for _, g in ipairs(Admin.AssignableGrades) do if g == newGrade then valid = true break end end
        if not valid then notify(src, 'bad', 'Grade inconnu.') return end

        local adminW   = P:getWeightOf(src)
        local targetW  = P:getWeight(P:getGrade(id))
        local newW     = P:getWeight(newGrade)
        -- On ne touche pas un joueur de grade >= au sien.
        if targetW >= adminW then notify(src, 'bad', 'Cible de grade égal ou supérieur.') return end
        -- On n'attribue pas un grade >= au sien (sauf fondateur, qui peut tout).
        if newW >= adminW and P:getGrade(src) ~= 'founder' then
            notify(src, 'bad', 'Vous ne pouvez pas attribuer ce grade.'); return
        end

        local ok = pcall(function() I:setGrade(id, newGrade) end)
        if not ok then notify(src, 'bad', 'Échec de l\'attribution.') return end
        logAction(src, 'grade', identOf(id), newGrade)
        notify(src, 'good', (GetPlayerName(id) or id) .. ' -> ' .. P:getLabel(newGrade))
        notify(id,  'streak', 'Votre grade est désormais : ' .. P:getLabel(newGrade))
        pushData(src)
        return
    end

    -- Gestion du classement : forcer l'ELO.
    if t == 'setElo' then
        if not can(src, 'setElo') then notify(src, 'bad', 'Droits insuffisants.') return end
        local id = onlineTarget(payload.id); if not id then return end
        local v = math.floor(tonumber(payload.value) or -1)
        if v < 0 then notify(src, 'bad', 'Valeur ELO invalide.') return end
        pcall(function() I:setField(id, 'elo', v) end)
        local ok, div = pcall(function() return exports.clutch_ranked:getDivision(v) end)
        if ok and div then pcall(function() I:setField(id, 'division', div) end) end
        logAction(src, 'set_elo', identOf(id), tostring(v))
        notify(src, 'good', ('ELO de %s -> %d'):format(GetPlayerName(id) or id, v))
        notify(id,  'info', 'Votre ELO a été ajusté par un administrateur : ' .. v)
        pushData(src)
        return
    end

    -- Gestion des récompenses : créditer de la monnaie.
    if t == 'currency' then
        if not can(src, 'currency') then notify(src, 'bad', 'Droits insuffisants.') return end
        local id = onlineTarget(payload.id); if not id then return end
        local amount = math.floor(tonumber(payload.amount) or 0)
        if amount == 0 then notify(src, 'bad', 'Montant nul.') return end
        local cur = (profileOf(id) or {}).currency or 0
        local newVal = math.max(0, cur + amount)
        pcall(function() I:setField(id, 'currency', newVal) end)
        logAction(src, 'currency', identOf(id), ('%+d -> %d'):format(amount, newVal))
        notify(src, 'good', ('Monnaie de %s : %+d (= %d)'):format(GetPlayerName(id) or id, amount, newVal))
        notify(id,  'info', ('Un administrateur vous a crédité de %d.'):format(amount))
        return
    end

    -- Remise à zéro des stats (kills/morts/victoires/défaites).
    if t == 'resetStats' then
        if not can(src, 'resetStats') then notify(src, 'bad', 'Droits insuffisants.') return end
        local id = onlineTarget(payload.id); if not id then return end
        for _, f in ipairs({ 'kills', 'deaths', 'wins', 'losses' }) do
            pcall(function() I:setField(id, f, 0) end)
        end
        logAction(src, 'reset_stats', identOf(id), GetPlayerName(id))
        notify(src, 'good', 'Stats de ' .. (GetPlayerName(id) or id) .. ' remises à zéro.')
        pushData(src)
        return
    end
end)
