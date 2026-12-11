fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_logs'
author 'CLUTCH PVP'
description 'Journalisation centralisée des actions sensibles (section 18)'
version '0.11.0'

dependencies { 'clutch_core', 'oxmysql' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    '@clutch_core/shared/utils.lua',
}
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}
