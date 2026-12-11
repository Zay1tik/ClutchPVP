--[[ clutch_identity — SERVEUR (Phase 2).
     Responsabilités :
       - vérifier les bannissements à la connexion (deferrals) ;
       - extraire l'identifiant stable du joueur ;
       - charger OU créer son profil dans la table clutch_players ;
       - garder le profil en cache serveur (source de vérité) ;
       - suivre le temps de jeu de la session ;
       - envoyer un profil « public » (sûr) au client ;
       - exposer des exports aux autres ressources.
     Dépendances runtime : oxmysql (MySQL), clutch_permissions (grade), clutch_core (log). ]]

local profiles = {}      -- [source] = ligne SQL complète (table clutch_players)
local sessionStart = {}  -- [source] = os.time() au chargement du profil

local function coreLog(level, msg)
    -- Passe par le log centralisé de clutch_core si dispo, sinon print.
    local ok = pcall(function() exports.clutch_core:log(level, msg) end)
    if not ok then print(('[clutch_identity][%s] %s'):format(level:upper(), msg)) end
end

--- Extrait l'identifiant primaire (ex: license:xxxx) d'un joueur connecté.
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

--- Construit le sous-ensemble sûr envoyé au client.
local function toPublic(row)
    local pub = {}
    for _, field in ipairs(Identity.PublicFields) do
        pub[field] = row[field]
    end
    pub.kd = Clutch.kd(row.kills or 0, row.deaths or 0)
    return pub
end

--- Charge le profil depuis la base, le crée s'il n'existe pas. Renvoie la ligne SQL.
local function loadOrCreate(identifier, playerName)
    local row = MySQL.single.await('SELECT * FROM clutch_players WHERE identifier = ?', { identifier })
    if not row then
        local newId = MySQL.insert.await(
            'INSERT INTO clutch_players (identifier, name, division) VALUES (?, ?, ?)',
            { identifier, playerName, Identity.DefaultDivision }
        )
        row = MySQL.single.await('SELECT * FROM clutch_players WHERE id = ?', { newId })
        coreLog('info', ('Nouveau profil créé : %s (#%s)'):format(playerName, newId))
    end
    return row
end

-- ---------- Vérification de ban à la connexion (deferrals) ----------
AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
    local src = source
    deferrals.defer()
    Wait(0)
    deferrals.update('CLUTCH PVP — vérification du compte...')

    local identifier = getIdentifier(src)
    if not identifier then
        deferrals.done('Connexion refusée : identifiant « ' .. Identity.PrimaryIdentifier .. ' » introuvable.')
        return
    end

    local ban = MySQL.single.await(
        'SELECT reason, expires_at FROM clutch_bans WHERE identifier = ? AND (expires_at IS NULL OR expires_at > NOW()) ORDER BY id DESC LIMIT 1',
        { identifier }
    )
    if ban then
        local suffix = ban.expires_at and (' (jusqu\'au ' .. tostring(ban.expires_at) .. ')') or ' (permanent)'
        deferrals.done('Vous êtes banni de CLUTCH PVP : ' .. (ban.reason or 'Non spécifié') .. suffix)
        return
    end

    deferrals.done()
end)

-- ---------- Chargement du profil quand le client est prêt ----------
RegisterNetEvent('clutch:identity:clientReady', function()
    local src = source
    if profiles[src] then
        -- Déjà chargé : on renvoie simplement le cache (évite le spam/exploit).
        TriggerClientEvent('clutch:identity:loaded', src, toPublic(profiles[src]))
        return
    end

    local identifier = getIdentifier(src)
    if not identifier then
        coreLog('warn', ('Chargement impossible pour la source %s : pas d\'identifiant'):format(src))
        return
    end

    local playerName = GetPlayerName(src) or Identity.DefaultName
    local row = loadOrCreate(identifier, playerName)

    -- Met à jour le pseudo et last_seen à chaque connexion.
    MySQL.update.await('UPDATE clutch_players SET name = ?, last_seen = NOW() WHERE id = ?', { playerName, row.id })
    row.name = playerName

    profiles[src] = row
    sessionStart[src] = os.time()

    -- Transmet le grade à clutch_permissions (autorité en mémoire côté serveur).
    pcall(function() exports.clutch_permissions:setGrade(src, row.grade) end)

    TriggerClientEvent('clutch:identity:loaded', src, toPublic(row))
    coreLog('info', ('Profil chargé : %s (ELO %s, grade %s)'):format(playerName, row.elo, row.grade))
end)

-- ---------- Sauvegarde du temps de jeu au départ ----------
AddEventHandler('playerDropped', function()
    local src = source
    local row = profiles[src]
    if row and sessionStart[src] then
        local delta = os.time() - sessionStart[src]
        if delta > 0 then
            MySQL.update('UPDATE clutch_players SET playtime = playtime + ?, last_seen = NOW() WHERE id = ?', { delta, row.id })
        end
    end
    profiles[src] = nil
    sessionStart[src] = nil
end)

-- ---------- Exports pour les autres ressources ----------

--- Renvoie le profil complet en cache (table SQL) ou nil si non chargé.
exports('getProfile', function(source)
    return profiles[source]
end)

--- Lit un champ du profil en cache. default si absent.
exports('getField', function(source, field, default)
    local row = profiles[source]
    if not row then return default end
    local value = row[field]
    if value == nil then return default end
    return value
end)

--- Met à jour le grade d'un joueur EN BASE + en cache + côté permissions.
--- Appelé par le panel admin (Phase 11). Autoritaire serveur uniquement.
exports('setGrade', function(source, grade)
    local row = profiles[source]
    if not row then return false end
    row.grade = grade
    MySQL.update('UPDATE clutch_players SET grade = ? WHERE id = ?', { grade, row.id })
    pcall(function() exports.clutch_permissions:setGrade(source, grade) end)
    return true
end)

-- Champs modifiables en base (whitelist = sécurité, évite l'injection de colonne).
local SETTABLE = {
    kills=true, deaths=true, wins=true, losses=true, elo=true,
    division=true, currency=true, grade=true, name=true, playtime=true,
}

--- Met à jour un champ du profil EN CACHE + EN BASE. Autoritaire serveur.
--- Utilisé par clutch_stats (kills/morts), clutch_ranked (elo)... en Phase 4+.
exports('setField', function(source, field, value)
    if not SETTABLE[field] then return false end
    local row = profiles[source]
    if not row then return false end
    row[field] = value
    MySQL.update('UPDATE clutch_players SET ' .. field .. ' = ? WHERE id = ?', { value, row.id })
    return true
end)
