--[[ clutch_core — point d'entrée SERVEUR.
     Rôle en Phase 1 :
       - vérifier que la base de données répond au démarrage ;
       - fournir un système de logs centralisé ;
       - exposer des exports communs aux autres ressources. ]]

local function log(level, msg)
    -- level : 'info' | 'warn' | 'error'
    print(('[clutch_core][%s] %s'):format(level:upper(), msg))
end

--- Export serveur : logs centralisés (utilisé par clutch_logs plus tard).
exports('log', log)

--- Export serveur : lecture de la version du framework.
exports('getVersion', function()
    return CLUTCH.Version
end)

CreateThread(function()
    log('info', ('Démarrage de %s — framework v%s (%s)'):format(Config.ServerName, CLUTCH.Version, CLUTCH.Codename))

    -- Vérifie la connexion à la base de données (oxmysql).
    -- MySQL.ready garantit que la connexion est établie avant la requête.
    MySQL.ready(function()
        local ok, result = pcall(function()
            return MySQL.scalar.await('SELECT 1')
        end)
        if ok and result == 1 then
            log('info', 'Connexion base de données : OK')
        else
            log('error', 'Connexion base de données : ÉCHEC — vérifie mysql_connection_string dans server.cfg')
        end
    end)
end)
