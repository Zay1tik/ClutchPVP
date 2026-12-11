--[[ clutch_lobby — CLIENT (Phase 3).
     Gère l'état « lobby » du joueur :
       - invincibilité (zone sécurisée) ;
       - armes retirées + tir et roue d'armes désactivés ;
       - déplacement libre conservé.
     Expose des exports pour que les futurs modes de jeu puissent faire
     sortir/entrer le joueur du lobby (enter/leave). ]]

local inLobby = false

--- Applique l'état protégé du lobby au joueur.
local function enterLobby()
    inLobby = true
    local ped = PlayerPedId()

    if Lobby.Invincible then
        SetEntityInvincible(ped, true)
        SetPlayerInvincible(PlayerId(), true)
    end
    if Lobby.DisableWeapons then
        RemoveAllPedWeapons(ped, true)
        SetCurrentPedWeapon(ped, GetHashKey("WEAPON_UNARMED"), true)
    end

    if Config.Debug then print('[clutch_lobby] entrée lobby (zone sécurisée)') end
end

--- Retire l'état lobby (utilisé par les modes de jeu en Phase 4+).
local function leaveLobby()
    inLobby = false
    local ped = PlayerPedId()
    SetEntityInvincible(ped, false)
    SetPlayerInvincible(PlayerId(), false)
    if Config.Debug then print('[clutch_lobby] sortie lobby') end
end

RegisterNetEvent('clutch:lobby:enter', enterLobby)
RegisterNetEvent('clutch:lobby:leave', leaveLobby)

-- Boucle : maintient les armes désactivées tant qu'on est au lobby.
-- Les désactivations de contrôles se ré-appliquent chaque frame, d'où le Wait(0)
-- UNIQUEMENT pendant que le joueur est au lobby (sinon Wait(500), léger).
CreateThread(function()
    while true do
        if inLobby and Lobby.DisableWeapons then
            local pid = PlayerId()
            DisablePlayerFiring(pid, true)        -- empêche de tirer
            DisableControlAction(0, 37, true)     -- roue d'armes (TAB)
            DisableControlAction(0, 140, true)    -- mêlée légère
            DisableControlAction(0, 141, true)    -- mêlée lourde
            DisableControlAction(0, 142, true)    -- mêlée alternative
            Wait(0)
        else
            Wait(500)
        end
    end
end)

-- Exports pour les autres ressources (modes de jeu).
exports('enter', enterLobby)
exports('leave', leaveLobby)
exports('isInLobby', function() return inLobby end)
