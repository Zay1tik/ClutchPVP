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
