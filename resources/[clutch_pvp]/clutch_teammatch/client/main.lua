--[[ clutch_teammatch — CLIENT (Phase 8). (Re)spawn de manche en équipe, détection
     de SA mort, retour lobby. L'isolation (routing bucket) est gérée côté serveur. ]]
local active = false
local reported = false

RegisterNetEvent('clutch:team:spawn', function(sp, protection)
    active = true
    reported = false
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

RegisterNetEvent('clutch:team:return', function()
    active = false
    exports.spawnmanager:forceRespawn()
end)

local function handleDeath()
    if not active or reported then return end
    reported = true
    TriggerServerEvent('clutch:team:death')
end
AddEventHandler('baseevents:onPlayerKilled', handleDeath)
AddEventHandler('baseevents:onPlayerDied', handleDeath)
