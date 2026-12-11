--[[ clutch_admin — CLIENT (Phase 11).
     Rôle du client : ouvrir le panel NUI (focus souris), relayer les clics vers
     le serveur, et appliquer les effets locaux (coords de téléport, soin) que le
     serveur AUTORISE. Le client ne décide jamais d'un droit : il demande, le
     serveur tranche. ]]

local open = false

local function setOpen(state)
    open = state
    SetNuiFocus(state, state)   -- focus souris + clavier uniquement panel ouvert
end

-- Commande d'ouverture : on ne vérifie RIEN côté client, on demande au serveur.
RegisterCommand(Admin.Command, function()
    if open then return end
    TriggerServerEvent('clutch:admin:request')
end, false)

-- Le serveur a validé l'accès : on ouvre et on injecte les données.
RegisterNetEvent('clutch:admin:open', function(data)
    setOpen(true)
    SendNUIMessage({ action = 'open', data = data })
end)

-- Rafraîchissement de la liste / des logs (après une action).
RegisterNetEvent('clutch:admin:data', function(data)
    SendNUIMessage({ action = 'data', data = data })
end)

-- Fiche joueur détaillée.
RegisterNetEvent('clutch:admin:info', function(info)
    SendNUIMessage({ action = 'info', info = info })
end)

-- ---------- Téléportation (le serveur orchestre, le client exécute) ----------
-- Le serveur me demande mes coordonnées (je suis le "fournisseur").
RegisterNetEvent('clutch:admin:reqcoords', function()
    local coords = GetEntityCoords(PlayerPedId())
    TriggerServerEvent('clutch:admin:coords', coords)
end)

-- Le serveur m'autorise à me déplacer vers ces coordonnées (je suis le "receveur").
RegisterNetEvent('clutch:admin:goto', function(coords)
    local ped = PlayerPedId()
    SetEntityCoords(ped, coords.x, coords.y, coords.z, false, false, false, false)
end)

-- ---------- Soin autorisé par le serveur ----------
RegisterNetEvent('clutch:admin:heal', function()
    local ped = PlayerPedId()
    SetEntityHealth(ped, GetEntityMaxHealth(ped))
    SetPedArmour(ped, 100)
    ClearPedBloodDamage(ped)
end)

-- ---------- Ponts NUI -> serveur ----------
RegisterNUICallback('close', function(_, cb)
    setOpen(false)
    cb({ ok = true })
end)

-- Toutes les actions passent par un seul callback : le serveur re-vérifie tout.
RegisterNUICallback('action', function(payload, cb)
    if type(payload) ~= 'table' then cb({ ok = false }) return end
    TriggerServerEvent('clutch:admin:action', payload)
    cb({ ok = true })
end)

-- Sécurité : si la ressource s'arrête panel ouvert, on rend le focus.
AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and open then SetNuiFocus(false, false) end
end)
