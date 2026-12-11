--[[ Configuration du mode FFA. Les arènes sont AJOUTABLES ici sans toucher au
     code principal (section 6 du cahier des charges). ]]
FFA = FFA or {}

FFA.RespawnDelay    = 3    -- secondes avant réapparition après la mort
FFA.SpawnProtection = 3    -- secondes d'invincibilité après (re)spawn
FFA.ZoneBuffer      = 40.0 -- marge (m) hors zone avant téléportation forcée

-- Arènes : center/radius = zone de combat ; spawns = points d'apparition.
FFA.Arenas = {
    sandy = {
        label = 'Sandy Shores',
        zone  = { center = { x = 1700.0, y = 3280.0, z = 41.0 }, radius = 160.0 },
        spawns = {
            { x = 1690.0, y = 3270.0, z = 41.1, heading = 120.0 },
            { x = 1740.0, y = 3300.0, z = 41.1, heading = 200.0 },
            { x = 1660.0, y = 3310.0, z = 41.1, heading = 300.0 },
            { x = 1720.0, y = 3240.0, z = 41.1, heading = 20.0  },
        },
    },
    warehouse = {
        label = 'Entrepôt',
        zone  = { center = { x = 1060.0, y = -2000.0, z = 31.0 }, radius = 120.0 },
        spawns = {
            { x = 1040.0, y = -1990.0, z = 31.1, heading = 90.0  },
            { x = 1080.0, y = -2010.0, z = 31.1, heading = 270.0 },
            { x = 1060.0, y = -1970.0, z = 31.1, heading = 180.0 },
        },
    },
}

FFA.DefaultArena = 'sandy'
