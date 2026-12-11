--[[ clutch_scoreboard — CLIENT (Phase 5).
     Affiche le scoreboard NUI tant que le joueur maintient la touche dédiée
     (INPUT_MULTIPLAYER_INFO, « Z » par défaut). Données réelles reçues de
     clutch_ffa via clutch:ffa:scoreboard. Affichage seul : pas de focus NUI. ]]

local rows = {}
local visible = false

RegisterNetEvent('clutch:ffa:scoreboard', function(list)
    rows = list or {}
    if visible then
        SendNUIMessage({ action = 'scoreboard:show', rows = rows })
    end
end)

local function show()
    visible = true
    SendNUIMessage({ action = 'scoreboard:show', rows = rows })
end
local function hide()
    visible = false
    SendNUIMessage({ action = 'scoreboard:hide' })
end

-- Boucle d'entrée : léger quand la touche n'est pas pressée.
CreateThread(function()
    while true do
        -- Ne montrer que s'il y a des données (= on est dans un mode qui l'alimente).
        if #rows > 0 and IsControlPressed(0, 20) then
            if not visible then show() end
            Wait(80)
        else
            if visible then hide() end
            Wait(200)
        end
    end
end)
