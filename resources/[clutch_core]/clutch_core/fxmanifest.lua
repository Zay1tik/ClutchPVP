--[[
    CLUTCH PVP — clutch_core
    Ressource fondatrice du framework standalone.
    Fournit : config partagée, utilitaires, système de logs, bus d'événements
    et exports communs utilisés par toutes les autres ressources clutch_*.
    Doit démarrer AVANT toute autre ressource clutch_*.
]]

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_core'
author 'CLUTCH PVP'
description 'Noyau du framework CLUTCH PVP (utilitaires, config, logs, events)'
version '0.1.0'

-- ox_lib doit être démarré avant clutch_core (voir server.cfg)
dependencies {
    'ox_lib',
    'oxmysql',
}

shared_scripts {
    '@ox_lib/init.lua',   -- charge la lib ox_lib (import global `lib`)
    'shared/config.lua',
    'shared/utils.lua',
    'shared/version.lua',
}

client_scripts {
    'client/main.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua', -- expose l'objet global MySQL
    'server/main.lua',
}
