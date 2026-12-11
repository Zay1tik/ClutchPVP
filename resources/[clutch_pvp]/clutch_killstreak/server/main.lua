--[[ clutch_killstreak — SERVEUR (Phase 4).
     Suit la série de kills en cours de chaque joueur (remise à zéro à la mort).
     Autoritaire serveur. Appelé par les modes de jeu (FFA...). ]]

local streaks = {}  -- [source] = nombre de kills consécutifs

--- Incrémente la série du tueur. Renvoie streak courant + label de palier atteint (ou nil).
local function addKill(source)
    streaks[source] = (streaks[source] or 0) + 1
    local streak = streaks[source]
    local reached = nil
    for _, tier in ipairs(Killstreak.Tiers) do
        if tier.kills == streak then
            reached = tier.label
            break
        end
    end
    if reached then
        -- Annonce à tout le serveur (le nom est résolu côté serveur).
        local name = GetPlayerName(source) or 'Joueur'
        TriggerClientEvent('clutch:killstreak:announce', -1, name, reached, streak)
    end
    return streak, reached
end
exports('addKill', addKill)

--- Remise à zéro à la mort.
local function reset(source)
    streaks[source] = 0
end
exports('reset', reset)

exports('getStreak', function(source)
    return streaks[source] or 0
end)

AddEventHandler('playerDropped', function()
    streaks[source] = nil
end)
