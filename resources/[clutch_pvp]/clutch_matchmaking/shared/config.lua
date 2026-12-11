--[[ Paramètres du matchmaking. La fenêtre ELO s'élargit avec l'attente :
     s'adapte à la population (serveur peu peuplé = fenêtre large → ça matche quand même). ]]
Matchmaking = Matchmaking or {}
Matchmaking.TickInterval = 2     -- secondes entre deux passes de mise en relation
Matchmaking.EloBase      = 150   -- fenêtre ELO initiale
Matchmaking.EloPerSec    = 25    -- élargissement par seconde d'attente
Matchmaking.EloMax       = 1200  -- fenêtre max (au-delà : on matche quoi qu'il arrive)

-- Config du 1v1 matchmaké (match d'équipe de taille 1 exécuté par clutch_teammatch).
Matchmaking.Mode1v1 = {
    mode = '1v1', size = 1, rounds = 5, roundDelay = 3, protection = 2, ranked = true,
    arenas = {
        {
            label = 'Arène 1v1',
            teamA = { { x = 1680.0, y = 3290.0, z = 41.1, heading = 180.0 } },
            teamB = { { x = 1700.0, y = 3230.0, z = 41.1, heading = 0.0 } },
        },
    },
}
