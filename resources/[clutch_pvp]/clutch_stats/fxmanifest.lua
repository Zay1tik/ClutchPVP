fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_stats'
author 'CLUTCH PVP'
description 'Statistiques persistantes (K/D, victoires, temps) + historique des matchs'
version '0.6.0'

dependencies { 'clutch_core', 'clutch_identity', 'oxmysql' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    '@clutch_core/shared/utils.lua',
}
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}
