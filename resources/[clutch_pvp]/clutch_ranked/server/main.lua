--[[ clutch_ranked — SERVEUR (Phase 10). Système compétitif ELO.
     RÈGLE ABSOLUE : tout le calcul ELO est CENTRALISÉ ICI et exécuté côté
     serveur. Aucun événement client ne peut modifier les points d'un joueur
     (il n'existe aucun handler réseau de mutation d'ELO). Les modes appellent
     applyMatch() en fin de match classé ; les joueurs ne font que consulter. ]]

-- ---------- Divisions ----------
local function getDivision(elo)
    local div = Ranked.Divisions[1].name
    for _, d in ipairs(Ranked.Divisions) do
        if elo >= d.min then div = d.name end
    end
    return div
end
exports('getDivision', getDivision)

-- ---------- Calcul ELO (formule Elo standard) ----------
local function expected(ra, rb)
    return 1.0 / (1.0 + 10.0 ^ ((rb - ra) / 400.0))
end

local function teamAvg(list)
    local sum, cnt = 0, 0
    for _, src in ipairs(list) do
        sum = sum + (exports.clutch_identity:getField(src, 'elo', Ranked.StartElo))
        cnt = cnt + 1
    end
    return (cnt > 0) and (sum / cnt) or Ranked.StartElo
end

--- Applique le résultat d'un match CLASSÉ. winners/losers = listes de sources.
--- Renvoie result[src] = { before, after, delta, division, promoted, demoted }.
exports('applyMatch', function(winners, losers)
    local wAvg, lAvg = teamAvg(winners), teamAvg(losers)
    local result = {}

    local function side(list, oppAvg, won)
        for _, src in ipairs(list) do
            if GetPlayerName(src) then
                local before = exports.clutch_identity:getField(src, 'elo', Ranked.StartElo)
                local exp    = expected(before, oppAvg)
                local delta  = math.floor(Ranked.KFactor * ((won and 1 or 0) - exp) + 0.5)
                local after  = math.max(0, before + delta)

                -- Persistance (cache + base, via identity). JAMAIS depuis le client.
                exports.clutch_identity:setField(src, 'elo', after)
                local sBefore = exports.clutch_identity:getField(src, 'season_elo', Ranked.StartElo)
                exports.clutch_identity:setField(src, 'season_elo', math.max(0, sBefore + delta))
                exports.clutch_identity:setField(src, won and 'season_wins' or 'season_losses',
                    (exports.clutch_identity:getField(src, won and 'season_wins' or 'season_losses', 0)) + 1)

                local divBefore, divAfter = getDivision(before), getDivision(after)
                if divAfter ~= divBefore then exports.clutch_identity:setField(src, 'division', divAfter) end

                result[src] = {
                    before = before, after = after, delta = delta, division = divAfter,
                    promoted = Ranked.rank(divAfter) > Ranked.rank(divBefore),
                    demoted  = Ranked.rank(divAfter) < Ranked.rank(divBefore),
                }

                -- Notification joueur.
                local sign = delta >= 0 and '+' or ''
                TriggerClientEvent('clutch:notify', src, won and 'good' or 'bad',
                    ('Classé : %s%d ELO (%d)'):format(sign, delta, after))
                if result[src].promoted then
                    TriggerClientEvent('clutch:notify', src, 'streak', 'Promotion : ' .. divAfter .. ' !')
                elseif result[src].demoted then
                    TriggerClientEvent('clutch:notify', src, 'bad', 'Relégation : ' .. divAfter)
                end
            end
        end
    end

    side(winners, lAvg, true)
    side(losers, wAvg, false)

    -- Détection sommaire de match suspect (delta anormal) → log pour revue admin.
    for src, r in pairs(result) do
        if math.abs(r.delta) > Ranked.KFactor then
            exports.clutch_core:log('warn', ('Ranked suspect : delta %d pour %s (à revoir)'):format(r.delta, GetPlayerName(src) or src))
        end
    end
    return result
end)

-- ---------- Abandons (pénalité robuste, même hors-ligne) ----------
exports('queueAbandon', function(identifier)
    if not identifier then return end
    MySQL.insert('INSERT INTO clutch_ranked_penalties (identifier, elo_delta, reason) VALUES (?, ?, ?)',
        { identifier, -Ranked.AbandonPenalty, 'abandon' })
    MySQL.update('UPDATE clutch_players SET ranked_abandons = ranked_abandons + 1 WHERE identifier = ?', { identifier })
end)

--- Applique les pénalités en attente d'un joueur au chargement (appelé par identity).
exports('applyPending', function(src)
    local identifier = exports.clutch_identity:getIdentifier(src)
    if not identifier then return end
    local rows = MySQL.query.await('SELECT id, elo_delta FROM clutch_ranked_penalties WHERE identifier = ?', { identifier })
    if not rows or #rows == 0 then return end
    local sum = 0
    for _, r in ipairs(rows) do sum = sum + r.elo_delta end
    local before = exports.clutch_identity:getField(src, 'elo', Ranked.StartElo)
    local after  = math.max(0, before + sum)
    exports.clutch_identity:setField(src, 'elo', after)
    exports.clutch_identity:setField(src, 'division', getDivision(after))
    local sB = exports.clutch_identity:getField(src, 'season_elo', Ranked.StartElo)
    exports.clutch_identity:setField(src, 'season_elo', math.max(0, sB + sum))
    MySQL.update('DELETE FROM clutch_ranked_penalties WHERE identifier = ?', { identifier })
    TriggerClientEvent('clutch:notify', src, 'bad', ('Pénalité d\'abandon appliquée : %d ELO'):format(sum))
end)

-- ---------- Classements ----------
exports('getLeaderboard', function(scope, limit)
    limit = math.min(math.max(tonumber(limit) or 10, 1), 100)
    local col = (scope == 'season') and 'season_elo' or 'elo'
    return MySQL.query.await(
        'SELECT name, ' .. col .. ' AS elo, division, wins, losses FROM clutch_players ORDER BY ' .. col .. ' DESC LIMIT ?',
        { limit }) or {}
end)

-- ---------- Commandes joueur ----------
RegisterCommand('rank', function(source)
    local p = exports.clutch_identity:getProfile(source)
    if not p then return end
    TriggerClientEvent('clutch:notify', source, 'info',
        ('%s — %d ELO (saison %d) — %d V / %d D'):format(p.division or '?', p.elo or 0, p.season_elo or 0, p.wins or 0, p.losses or 0))
end, false)

RegisterCommand('top', function(source, args)
    local scope = (args[1] == 'season') and 'season' or 'global'
    local rows = exports.clutch_ranked:getLeaderboard(scope, 10)
    TriggerClientEvent('clutch:notify', source, 'streak', 'Top 10 ' .. (scope == 'season' and 'Saison' or 'Général'))
    for i, r in ipairs(rows) do
        TriggerClientEvent('chat:addMessage', source, { args = { ('^5#%d'):format(i), ('%s — %d ELO (%s)'):format(r.name, r.elo, r.division) } })
    end
end, false)

-- ---------- Fin de saison (admin : fondateur/responsable) ----------
RegisterCommand('season', function(source, args)
    if source ~= 0 and not exports.clutch_permissions:hasPermission(source, 'manager') then
        return TriggerClientEvent('clutch:notify', source, 'bad', 'Réservé à l\'administration.')
    end
    if (args[1] or '') ~= 'end' then
        return TriggerClientEvent('clutch:notify', source, 'info', '/season end — clôt la saison, récompense le top et réinitialise.')
    end
    -- Récompenses du top selon SeasonRewards (monnaie), puis reset saison.
    local top = MySQL.query.await('SELECT id, name, season_elo FROM clutch_players ORDER BY season_elo DESC LIMIT 10') or {}
    for pos, row in ipairs(top) do
        local reward = Ranked.SeasonRewards[pos]
        if reward then
            MySQL.update('UPDATE clutch_players SET currency = currency + ? WHERE id = ?', { reward, row.id })
        end
    end
    MySQL.update('UPDATE clutch_players SET season_elo = ?, season_wins = 0, season_losses = 0', { Ranked.StartElo })
    MySQL.update('UPDATE clutch_meta SET v = v + 1 WHERE k = ?', { 'season' })
    exports.clutch_core:log('info', 'Saison clôturée, récompenses distribuées, ELO de saison réinitialisé.')
    if source ~= 0 then TriggerClientEvent('clutch:notify', source, 'good', 'Saison clôturée et récompenses distribuées.') end
end, true)
