--[[ clutch_logs — journalisation SERVEUR des actions sensibles (section 18).
     Toute action admin passe par ici. Écriture asynchrone (ne bloque pas le
     thread de jeu) ; lecture await pour l'affichage dans le panel. ]]

--- Enregistre une action. Les champs trop longs sont tronqués (colonnes bornées).
--- @param admin  string identifier de l'auteur (ou 'console')
--- @param action string type court : kick | ban | unban | grade | tp | elo | ...
--- @param target string|nil identifier de la cible (nil si N/A)
--- @param detail string|nil précisions lisibles
local function record(admin, action, target, detail)
    admin  = tostring(admin or 'console'):sub(1, 64)
    action = tostring(action or 'unknown'):sub(1, 32)
    target = target and tostring(target):sub(1, 64) or nil
    detail = detail and tostring(detail):sub(1, 255) or nil

    MySQL.insert('INSERT INTO clutch_admin_logs (admin, action, target, detail) VALUES (?, ?, ?, ?)',
        { admin, action, target, detail })

    -- Trace console serveur aussi (utile sans accès base).
    exports.clutch_core:log('info', ('[ADMIN] %s -> %s%s%s'):format(
        admin, action,
        target and (' @ ' .. target) or '',
        detail and (' : ' .. detail) or ''))
end

exports('record', record)

--- Renvoie les N dernières entrées (plus récentes d'abord), pour le panel.
exports('recent', function(limit)
    limit = math.floor(tonumber(limit) or 30)
    if limit < 1 then limit = 1 elseif limit > 200 then limit = 200 end
    return MySQL.query.await(
        'SELECT admin, action, target, detail, created_at FROM clutch_admin_logs ORDER BY id DESC LIMIT ?',
        { limit }) or {}
end)
