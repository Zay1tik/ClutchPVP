--[[ clutch_permissions — logique SERVEUR (autoritaire).
     Phase 1 : expose les helpers de lecture de grade. L'attribution persistante
     en base et le panel admin arrivent en Phase 11. ]]

-- Cache en mémoire : [source] = 'grade'. Rempli à la connexion (Phase 2).
local playerGrades = {}

--- Renvoie le grade d'un joueur (string). 'player' si non défini.
local function getGrade(source)
    return playerGrades[source] or Perms.DefaultGrade
end

--- Vérifie qu'un joueur a AU MOINS le poids du grade requis.
local function hasPermission(source, requiredGrade)
    local required = Perms.Grades[requiredGrade]
    if not required then return false end
    local current = Perms.Grades[getGrade(source)]
    if not current then return false end -- 'player' n'est pas dans Grades => aucun droit admin
    return current.weight >= required.weight
end

exports('getGrade', getGrade)
exports('hasPermission', hasPermission)

--- Attribution en mémoire (sera relié à la base + ACE en Phase 11).
exports('setGrade', function(source, grade)
    if grade ~= 'player' and not Perms.Grades[grade] then return false end
    playerGrades[source] = grade
    return true
end)

AddEventHandler('playerDropped', function()
    playerGrades[source] = nil
end)
