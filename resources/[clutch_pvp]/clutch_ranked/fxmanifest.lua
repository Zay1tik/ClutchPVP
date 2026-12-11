fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_ranked'
author 'CLUTCH PVP'
description 'Système Ranked / ELO (calcul serveur), divisions, saisons, classements'
version '0.10.0'

dependencies { 'clutch_core', 'clutch_identity', 'clutch_permissions', 'oxmysql' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    '@clutch_core/shared/utils.lua',
    'config.lua',
}
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}
