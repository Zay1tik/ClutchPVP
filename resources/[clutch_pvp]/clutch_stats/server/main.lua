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
