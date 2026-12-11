fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_ffa'
author 'CLUTCH PVP'
description 'Mode Free For All : arènes, respawn, killfeed, scoreboard, killstreaks'
version '0.4.0'

dependencies {
    'clutch_core', 'clutch_identity', 'clutch_lobby',
    'clutch_weapons', 'clutch_stats', 'clutch_killstreak',
}

shared_scripts {
    '@clutch_core/shared/config.lua',
    '@clutch_core/shared/utils.lua',
    'shared/config.lua',
}
client_scripts { 'client/main.lua' }
server_scripts { 'server/main.lua' }
