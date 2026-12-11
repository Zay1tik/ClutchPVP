--[[ clutch_duel — CLIENT (Phase 7).
     Spawn de manche, détection de SA mort (rapport serveur), retour lobby.
     Les commandes /duel sont gérées côté serveur ; le score/écran de fin sont
     affichés par clutch_hud (NUI) qui écoute clutch:duel:score / clutch:duel:end. ]]

local duelActive = false
local reported   = false

RegisterNetEvent('clutch:duel:spawn', function(sp, protection)
    duelActive = true
    reported   = false
    pcall(function() exports.clutch_lobby:leave() end)

    local ped = PlayerPedId()
    DoScreenFadeOut(200)
    Wait(250)
    SetEntityCoordsNoOffset(ped, sp.x + 0.0, sp.y + 0.0, sp.z + 0.0, false, false, false)
    SetEntityHeading(ped, sp.heading + 0.0)
    NetworkResurrectLocalPlayer(sp.x + 0.0, sp.y + 0.0, sp.z + 0.0, sp.heading + 0.0, true, false)
    SetEntityHealth(ped, GetEntityMaxHealth(ped))
    ClearPedBloodDamage(ped)
    Wait(50)
    DoScreenFadeIn(300)

    if protection and protection > 0 then
        SetPlayerInvincible(PlayerId(), true)
        SetTimeout(protection * 1000, function() SetPlayerInvincible(PlayerId(), false) end)
    end
end)

RegisterNetEvent('clutch:duel:return', function()
    duelActive = false
    exports.spawnmanager:forceRespawn()
end)

local function handleDeath()
    if not duelActive or reported then return end
    reported = true
    TriggerServerEvent('clutch:duel:death')
end
AddEventHandler('baseevents:onPlayerKilled', handleDeath)
AddEventHandler('baseevents:onPlayerDied', handleDeath)
