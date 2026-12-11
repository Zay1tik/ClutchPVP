--[[ clutch_weapons — CLIENT (Phase 4).
     Applique le loadout reçu du serveur sur le joueur. ]]

RegisterNetEvent('clutch:weapons:give', function(items)
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)
    for _, item in ipairs(items or {}) do
        GiveWeaponToPed(ped, GetHashKey(item.name), item.ammo or 0, false, false)
    end
    if Config.Debug then print('[clutch_weapons] loadout appliqué (' .. #(items or {}) .. ' armes)') end
end)
