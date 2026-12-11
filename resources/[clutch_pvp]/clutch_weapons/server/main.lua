--[[ clutch_weapons — SERVEUR (Phase 4).
     Gère le loadout préféré de chaque joueur et l'attribution des armes.
     L'attribution réelle se fait côté client (natives GiveWeaponToPed), mais
     le choix est validé ICI contre la config (anti-triche : un client ne peut
     pas réclamer une arme hors loadout). ]]

local preferred = {}  -- [source] = clé de loadout

--- Valide et enregistre le loadout préféré d'un joueur.
local function setPreferred(source, key)
    if not Weapons.Loadouts[key] then return false end
    preferred[source] = key
    return true
end
exports('setPreferred', setPreferred)

exports('getPreferred', function(source)
    return preferred[source] or Weapons.Default
end)

--- Donne un loadout au joueur (envoie la liste validée au client).
local function giveLoadout(source, key)
    key = key or preferred[source] or Weapons.Default
    local loadout = Weapons.Loadouts[key]
    if not loadout then return false end
    TriggerClientEvent('clutch:weapons:give', source, loadout.items)
    return true
end
exports('giveLoadout', giveLoadout)

-- Commande de test : /loadout <clé>  (le menu NUI viendra en Phase 5).
RegisterCommand('loadout', function(source, args)
    local key = args[1]
    if setPreferred(source, key) then
        TriggerClientEvent('chat:addMessage', source, { args = { '^5CLUTCH', 'Loadout défini : ' .. key } })
    else
        local keys = {}
        for k in pairs(Weapons.Loadouts) do keys[#keys+1] = k end
        TriggerClientEvent('chat:addMessage', source, { args = { '^1CLUTCH', 'Loadout inconnu. Dispo : ' .. table.concat(keys, ', ') } })
    end
end, false)

AddEventHandler('playerDropped', function()
    preferred[source] = nil
end)
