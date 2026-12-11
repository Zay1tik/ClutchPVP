--[[ clutch_hud — CLIENT (Phase 5).
     Pont Lua -> NUI pour le HUD compétitif, le killfeed et les notifications.
     Se branche sur les événements réels émis par clutch_ffa / clutch_killstreak.
     Aucun focus NUI : ce sont des overlays d'affichage (pas de clic). ]]

local enabled = Hud.Enabled

local function send(action, data)
    if not enabled then return end
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

-- Initialise la position du HUD au démarrage.
AddEventHandler('onClientResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    send('init', { position = Hud.Position, enabled = enabled })
end)

-- ---------- Données HUD (poussées par les modes de jeu) ----------
RegisterNetEvent('clutch:hud:set',  function(data) send('hud:set', data) end)
RegisterNetEvent('clutch:hud:show', function(data) send('hud:show', data) end)
RegisterNetEvent('clutch:hud:hide', function()     send('hud:hide') end)

-- ---------- Killfeed (émis par clutch_ffa, serveur -> clients) ----------
RegisterNetEvent('clutch:ffa:killfeed', function(killer, victim)
    send('killfeed', { killer = killer, victim = victim })
end)

-- ---------- Duel 1v1 (score en direct + écran de fin) ----------
RegisterNetEvent('clutch:duel:score', function(data) send('duel:score', data) end)
RegisterNetEvent('clutch:duel:end',   function(data) send('duel:end', data) end)
RegisterNetEvent('clutch:team:score', function(data) send('duel:score', data) end)  -- réutilise le widget
RegisterNetEvent('clutch:team:end',   function(data) send('duel:end', data) end)

-- ---------- Notifications (locales ou serveur) ----------
local function notify(ntype, text)
    send('notify', { ntype = ntype or 'info', text = text or '' })
end
RegisterNetEvent('clutch:notify', notify)   -- déclenchable serveur ET local
AddEventHandler('clutch:notify', notify)
exports('notify', notify)

-- ---------- Activation / désactivation ----------
RegisterCommand('hud', function()
    enabled = not enabled
    if enabled then
        SendNUIMessage({ action = 'init', position = Hud.Position, enabled = true })
        notify('info', 'HUD activé')
    else
        SendNUIMessage({ action = 'hud:hide' })
        SendNUIMessage({ action = 'init', enabled = false })
    end
end, false)
