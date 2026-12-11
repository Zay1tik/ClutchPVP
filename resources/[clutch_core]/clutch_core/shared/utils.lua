--[[ Utilitaires partagés. Fonctions pures, sans état, utilisables des deux côtés.
     Accessibles globalement via la table `Clutch`. ]]

Clutch = Clutch or {}

--- Arrondit un nombre à n décimales.
function Clutch.round(value, decimals)
    local mult = 10 ^ (decimals or 0)
    return math.floor(value * mult + 0.5) / mult
end

--- Calcule un ratio K/D en évitant la division par zéro.
function Clutch.kd(kills, deaths)
    if deaths <= 0 then return kills end
    return Clutch.round(kills / deaths, 2)
end

--- Vérifie qu'une valeur est bien un nombre dans [min, max]. Base de l'anti-triche
--- côté serveur : ne jamais faire confiance à une valeur venant du client.
function Clutch.isNumberInRange(value, min, max)
    if type(value) ~= 'number' then return false end
    if value ~= value then return false end -- NaN
    return value >= min and value <= max
end

--- Clamp simple.
function Clutch.clamp(value, min, max)
    if value < min then return min end
    if value > max then return max end
    return value
end

--- Convertit des secondes en format mm:ss (affichage HUD/scoreboard).
function Clutch.formatTime(seconds)
    seconds = math.max(0, math.floor(seconds))
    return string.format('%02d:%02d', math.floor(seconds / 60), seconds % 60)
end
