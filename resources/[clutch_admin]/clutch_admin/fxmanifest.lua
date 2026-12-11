fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_admin'
author 'CLUTCH PVP'
description 'Panel admin sécurisé (joueurs, kick, ban, grades, téléport, stats, ELO)'
version '0.11.0'

dependencies { 'clutch_core', 'clutch_permissions', 'clutch_identity', 'clutch_logs', 'oxmysql' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    '@clutch_core/shared/utils.lua',
    '@clutch_permissions/shared/config.lua',
    'config.lua',
}
client_scripts { 'client/main.lua' }
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}

ui_page 'html/index.html'
files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
}
