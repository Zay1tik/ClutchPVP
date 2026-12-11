fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_identity'
author 'CLUTCH PVP'
description "Identification sécurisée du joueur (license) et chargement du profil"
version '0.2.0'

dependencies { 'clutch_core', 'clutch_permissions', 'oxmysql' }

shared_scripts {
    -- Les fichiers partagés du noyau sont chargés ICI pour exposer
    -- Config / Clutch / CLUTCH dans le runtime de cette ressource.
    '@clutch_core/shared/config.lua',
    '@clutch_core/shared/utils.lua',
    '@clutch_core/shared/version.lua',
    'shared/config.lua',
}
client_scripts { 'client/main.lua' }
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}
