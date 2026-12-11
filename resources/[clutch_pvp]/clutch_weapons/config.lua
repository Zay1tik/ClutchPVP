--[[ Classes d'armes et loadouts. 100% configurable sans toucher au code (section 11).
     Les noms sont les hash d'armes natives GTA V. ]]
Weapons = Weapons or {}

Weapons.Loadouts = {
    rifle = {
        label = 'Fusil d\'assaut',
        items = {
            { name = 'WEAPON_CARBINERIFLE', ammo = 250 },
            { name = 'WEAPON_PISTOL',       ammo = 90  },
        },
    },
    sniper = {
        label = 'Sniper',
        items = {
            { name = 'WEAPON_HEAVYSNIPER', ammo = 50 },
            { name = 'WEAPON_PISTOL',      ammo = 90 },
        },
    },
}

-- Loadout par défaut si le joueur n'a rien choisi.
Weapons.Default = 'rifle'
