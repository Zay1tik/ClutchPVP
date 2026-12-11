fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_teammatch'
author 'CLUTCH PVP'
description 'Moteur générique de match par équipe (rounds, instances, score) pour 2v2/5v5'
version '0.8.0'

dependencies {
    'clutch_core', 'clutch_identity', 'clutch_lobby', 'clutch_weapons', 'clutch_stats',
}

shared_scripts {
    '@clutch_core/shared/config.lua',
    '@clutch_core/shared/utils.lua',
}
client_scripts { 'client/main.lua' }
server_scripts { 'server/main.lua' }
