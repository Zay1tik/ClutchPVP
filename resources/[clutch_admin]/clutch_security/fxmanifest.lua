fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_security'
author 'CLUTCH PVP'
description 'Anti-triche serveur : rate limiting, validation d\'arguments, flags/alertes (section 19)'
version '0.12.0'

dependencies { 'clutch_core', 'clutch_permissions', 'clutch_logs' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    '@clutch_core/shared/utils.lua',
    'config.lua',
}
server_scripts { 'server/main.lua' }
