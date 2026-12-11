--[[ Paramètres du système Ranked / ELO (section 10). Calcul fait SERVEUR. ]]
Ranked = Ranked or {}

Ranked.StartElo = 1000
Ranked.KFactor  = 32   -- amplitude du gain/perte ELO par match

-- Divisions par palier d'ELO (seuil minimal croissant).
Ranked.Divisions = {
    { name = 'Bronze',      min = 0    },
    { name = 'Silver',      min = 1000 },
    { name = 'Gold',        min = 1300 },
    { name = 'Platinum',    min = 1600 },
    { name = 'Diamond',     min = 1900 },
    { name = 'Master',      min = 2200 },
    { name = 'Grandmaster', min = 2500 },
    { name = 'Challenger',  min = 2800 },
}

-- Index (rang) d'une division par son nom (1 = Bronze ... 8 = Challenger).
function Ranked.rank(divName)
    for i, d in ipairs(Ranked.Divisions) do if d.name == divName then return i end end
    return 0
end

-- Pénalité ELO fixe pour un abandon de match classé (appliquée côté serveur).
Ranked.AbandonPenalty = 30

-- Récompenses de fin de saison : monnaie accordée selon le rang final (top N).
-- Clé = position (1 = premier), valeur = monnaie. Les autres n'ont rien.
Ranked.SeasonRewards = {
    [1] = 5000,
    [2] = 3000,
    [3] = 2000,
    [4] = 1000,
    [5] = 1000,
}
