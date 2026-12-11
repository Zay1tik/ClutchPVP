--[[ clutch_stats — SERVEUR (Phase 4).
     Mutations des statistiques persistantes. Source de vérité = serveur.
     S'appuie sur clutch_identity (profil en cache + setField qui écrit en base).
     Les modes de jeu (FFA, duel...) appellent addKill / addDeath. ]]

local function profile(source)
    return exports.clutch_identity:getProfile(source)
end

--- Incrémente les kills (cache + base). Renvoie le nouveau total, ou nil.
local function addKill(source)
    local p = profile(source)
    if not p then return nil end
    local total = (p.kills or 0) + 1
    exports.clutch_identity:setField(source, 'kills', total)
    return total
end
exports('addKill', addKill)

--- Incrémente les morts (cache + base). Renvoie le nouveau total, ou nil.
local function addDeath(source)
    local p = profile(source)
    if not p then return nil end
    local total = (p.deaths or 0) + 1
    exports.clutch_identity:setField(source, 'deaths', total)
    return total
end
exports('addDeath', addDeath)

--- Incrémente victoires ou défaites ('wins' | 'losses').
exports('addResult', function(source, field)
    if field ~= 'wins' and field ~= 'losses' then return nil end
    local p = profile(source)
    if not p then return nil end
    local total = (p[field] or 0) + 1
    exports.clutch_identity:setField(source, field, total)
    return total
end)

--- Lecture rapide des stats de combat d'un joueur.
exports('getStats', function(source)
    local p = profile(source)
    if not p then return nil end
    return {
        kills = p.kills or 0,
        deaths = p.deaths or 0,
        kd = Clutch.kd(p.kills or 0, p.deaths or 0),
        wins = p.wins or 0,
        losses = p.losses or 0,
    }
end)

-- ---------- Historique des matchs (Phase 6) ----------

--- Enregistre un match dans clutch_match_history.
--- data = { mode, result (nil|'win'|'loss'|'draw'), kills, deaths, elo_before, elo_after }
exports('recordMatch', function(source, data)
    local p = profile(source)
    if not p or not data then return false end
    MySQL.insert([[
        INSERT INTO clutch_match_history
            (player_id, mode, result, kills, deaths, elo_before, elo_after)
        VALUES (?, ?, ?, ?, ?, ?, ?)
    ]], {
        p.id, data.mode or 'ffa', data.result,
        data.kills or 0, data.deaths or 0,
        data.elo_before or p.elo or 0, data.elo_after or p.elo or 0,
    })
    return true
end)

--- Lit l'historique récent d'un joueur (pour le profil, Phase 6+).
--- Renvoie une liste de lignes (await : appeler dans un thread).
exports('getHistory', function(source, limit)
    local p = profile(source)
    if not p then return {} end
    limit = math.min(math.max(tonumber(limit) or 10, 1), 50)
    return MySQL.query.await([[
        SELECT mode, result, kills, deaths, elo_before, elo_after, played_at
        FROM clutch_match_history
        WHERE player_id = ?
        ORDER BY played_at DESC
        LIMIT ?
    ]], { p.id, limit }) or {}
end)
