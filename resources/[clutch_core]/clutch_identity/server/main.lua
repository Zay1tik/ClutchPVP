--[[ clutch_identity — SERVEUR.
     Phase 1 : expose un helper pour extraire l'identifiant stable d'un joueur.
     La création/lecture du profil en base (table clutch_players) sera câblée en
     Phase 2 une fois le schéma appliqué. ]]

--- Extrait l'identifiant primaire (ex: license) d'un joueur connecté.
--- Renvoie nil si introuvable.
local function getIdentifier(source)
    local wanted = Identity.PrimaryIdentifier
    for _, id in ipairs(GetPlayerIdentifiers(source) or {}) do
        if id:sub(1, #wanted + 1) == (wanted .. ':') then
            return id
        end
    end
    return nil
end

exports('getIdentifier', getIdentifier)
