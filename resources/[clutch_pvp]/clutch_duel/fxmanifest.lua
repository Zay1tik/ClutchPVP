fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_duel'
author 'CLUTCH PVP'
description 'Mode 1v1 : invitations, manches, score en direct, écran de fin, historique'
version '0.7.0'

dependencies {
    'clutch_core', 'clutch_identity', 'clutch_lobby',
    'clutch_weapons', 'clutch_stats',
}

shared_scripts {
    '@clutch_core/shared/config.lua',
    '@clutch_core/shared/utils.lua',
    'shared/config.lua',
}
client_scripts { 'client/main.lua' }
server_scripts { 'server/main.lua' }
