--[[ clutch_ffa — CLIENT (Phase 4 + Phase 5).
     - commandes /ffa join [arène] et /ffa leave
     - (re)spawn + protection de spawn
     - détection de SA propre mort (rapport au serveur qui valide)
     - limite de zone de combat
     Le killfeed, le scoreboard, le HUD et les notifications sont gérés par les
     ressources NUI (clutch_hud, clutch_scoreboard) qui écoutent les mêmes events. ]]

local ffaActive = false
local reported  = false
local zone      = nil

RegisterCommand('ffa', function(_, args)
    local sub = (args[1] or ''):lower()
    if sub == 'join' then
        TriggerServerEvent('clutch:ffa:join', args[2])
    elseif sub == 'leave' then
        TriggerServerEvent('clutch:ffa:leave')
    else
        TriggerEvent('chat:addMessage', { args = { '^5CLUTCH FFA', 'Usage : /ffa join [arène] | /ffa leave' } })
    end
end, false)

RegisterNetEvent('clutch:ffa:spawn', function(sp, zoneData, protection)
    ffaActive = true
    reported  = false
    zone      = zoneData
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
        SetTimeout(protection * 1000, function()
            SetPlayerInvincible(PlayerId(), false)
        end)
    end
end)

RegisterNetEvent('clutch:ffa:returnLobby', function()
    ffaActive = false
    zone = nil
    exports.spawnmanager:forceRespawn()
end)

local function handleDeath()
    if not ffaActive or reported then return end
    reported = true
    local ped = PlayerPedId()
    local killerEntity = GetPedSourceOfDeath(ped)
    local killerServerId = nil
    if killerEntity and killerEntity ~= 0 and DoesEntityExist(killerEntity)
        and IsEntityAPed(killerEntity) and IsPedAPlayer(killerEntity) then
        local kIdx = NetworkGetPlayerIndexFromPed(killerEntity)
        if kIdx ~= -1 then killerServerId = GetPlayerServerId(kIdx) end
    end
    TriggerServerEvent('clutch:ffa:death', killerServerId, GetPedCauseOfDeath(ped))
end
AddEventHandler('baseevents:onPlayerKilled', handleDeath)
AddEventHandler('baseevents:onPlayerDied', handleDeath)

CreateThread(function()
    while true do
        if ffaActive and zone then
            local p = GetEntityCoords(PlayerPedId())
            local c = zone.center
            local dist = #(vector3(p.x, p.y, p.z) - vector3(c.x, c.y, c.z))
            if dist > zone.radius then
                BeginTextCommandPrint('STRING')
                AddTextComponentSubstringPlayerName('~r~Reviens dans la zone de combat !')
                EndTextCommandPrint(1500, true)
                if dist > zone.radius + FFA.ZoneBuffer then
                    SetEntityCoordsNoOffset(PlayerPedId(), c.x + 0.0, c.y + 0.0, c.z + 0.0, false, false, false)
                end
            end
            Wait(1000)
        else
            -- Hors combat : la boucle dort plus longtemps (quasi nulle en CPU
            -- même à 128 joueurs, puisque seuls les joueurs en FFA travaillent).
            Wait(2000)
        end
    end
end)
