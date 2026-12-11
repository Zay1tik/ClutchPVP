--[[ Configuration du mode 1v1 (duel). ]]
Duel = Duel or {}

Duel.Rounds          = 5    -- manches : best-of (ici, premier à 3 gagne)
Duel.RoundDelay      = 3    -- secondes entre deux manches
Duel.SpawnProtection = 2    -- secondes d'invincibilité au (re)spawn de manche
Duel.InviteTimeout   = 30   -- secondes avant expiration d'une invitation

-- Nombre de manches à gagner pour remporter le duel (majorité).
function Duel.winsNeeded()
    return math.floor(Duel.Rounds / 2) + 1
end

-- Arènes de duel : exactement 2 points de spawn opposés par arène.
Duel.Arenas = {
    arena1 = {
        label = 'Arène Alpha',
        spawns = {
            { x = 1680.0, y = 3290.0, z = 41.1, heading = 180.0 },
            { x = 1700.0, y = 3230.0, z = 41.1, heading = 0.0   },
        },
    },
    arena2 = {
        label = 'Arène Bravo',
        spawns = {
            { x = 1050.0, y = -2000.0, z = 31.1, heading = 90.0  },
            { x = 1090.0, y = -1990.0, z = 31.1, heading = 270.0 },
        },
    },
}
Duel.DefaultArena = 'arena1'
