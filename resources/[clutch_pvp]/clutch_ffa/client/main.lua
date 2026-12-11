--[[ clutch_ffa — CLIENT (Phase 4).
     - commandes /ffa join [arène] et /ffa leave
     - (re)spawn dans l'arène + protection de spawn
     - détection de SA propre mort (puis rapport au serveur qui valide)
     - limite de zone de combat (avertissement + téléportation si on sort)
     - killfeed + scoreboard (affichage natif ; version NUI en Phase 5) ]]

local ffaActive = false
local reported  = false            -- évite de signaler deux fois la même mort
local zone      = nil              -- { center = {x,y,z}, radius }
local scoreboard = {}              -- dernière liste reçue

-- ---------- Commandes ----------
RegisterCommand('ffa', function(_, args)
    local sub = (args[1] or ''):lower()
    if sub == 'join' then
        TriggerServerEvent('clutch:ffa:join', args[2])   -- args[2] = clé d'arène (optionnel)
    elseif sub == 'leave' then
        TriggerServerEvent('clutch:ffa:leave')
    else
        TriggerEvent('chat:addMessage', { args = { '^5CLUTCH FFA', 'Usage : /ffa join [arène] | /ffa leave' } })
    end
end, false)

-- ---------- (Re)spawn dans l'arène ----------
RegisterNetEvent('clutch:ffa:spawn', function(sp, zoneData, protection)
    ffaActive = true
    reported  = false
    zone      = zoneData

    -- Quitte l'état lobby (retire l'invincibilité du lobby).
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

    -- Protection de spawn : invincible quelques secondes.
    if protection and protection > 0 then
        SetPlayerInvincible(PlayerId(), true)
        SetTimeout(protection * 1000, function()
            SetPlayerInvincible(PlayerId(), false)
        end)
    end
end)

-- ---------- Retour au lobby ----------
RegisterNetEvent('clutch:ffa:returnLobby', function()
    ffaActive = false
    zone = nil
    scoreboard = {}
    -- forceRespawn rappelle le callback de spawn du lobby (clutch_spawn).
    exports.spawnmanager:forceRespawn()
end)

-- ---------- Détection de la mort ----------
local function handleDeath()
    if not ffaActive or reported then return end
    reported = true
    local ped = PlayerPedId()
    local killerEntity = GetPedSourceOfDeath(ped)
    local weaponHash   = GetPedCauseOfDeath(ped)
    local killerServerId = nil
    if killerEntity and killerEntity ~= 0 and DoesEntityExist(killerEntity)
        and IsEntityAPed(killerEntity) and IsPedAPlayer(killerEntity) then
        local kIdx = NetworkGetPlayerIndexFromPed(killerEntity)
        if kIdx ~= -1 then killerServerId = GetPlayerServerId(kIdx) end
    end
    TriggerServerEvent('clutch:ffa:death', killerServerId, weaponHash)
end

AddEventHandler('baseevents:onPlayerKilled', handleDeath)
AddEventHandler('baseevents:onPlayerDied', handleDeath)

-- ---------- Limite de zone de combat ----------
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
                    -- Trop loin : repli au centre de l'arène.
                    SetEntityCoordsNoOffset(PlayerPedId(), c.x + 0.0, c.y + 0.0, c.z + 0.0, false, false, false)
                end
            end
            Wait(1000)
        else
            Wait(1000)
        end
    end
end)

-- ---------- Killfeed ----------
RegisterNetEvent('clutch:ffa:killfeed', function(killer, victim)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(('~p~%s~s~  ☠  %s'):format(killer, victim))
    EndTextCommandThefeedPostTicker(false, true)
end)

-- ---------- Scoreboard (maintien d'une touche) ----------
RegisterNetEvent('clutch:ffa:scoreboard', function(list)
    scoreboard = list or {}
end)

local function drawTxt(text, x, y, scale)
    SetTextFont(4); SetTextScale(scale, scale); SetTextColour(255, 255, 255, 230)
    SetTextOutline()
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

CreateThread(function()
    while true do
        if ffaActive and IsControlPressed(0, 20) then  -- INPUT_MULTIPLAYER_INFO (Z par défaut)
            DrawRect(0.5, 0.35, 0.28, 0.5, 0, 0, 0, 160)
            drawTxt('~p~CLUTCH FFA — Scoreboard', 0.40, 0.13, 0.5)
            local y = 0.18
            for i, row in ipairs(scoreboard) do
                if i > 16 then break end
                drawTxt(('%d. %s'):format(i, row.name), 0.385, y, 0.4)
                drawTxt(('%d / %d'):format(row.kills, row.deaths), 0.56, y, 0.4)
                y = y + 0.028
            end
            Wait(0)
        else
            Wait(200)
        end
    end
end)
