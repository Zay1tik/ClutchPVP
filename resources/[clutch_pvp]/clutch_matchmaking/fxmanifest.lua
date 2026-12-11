fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_matchmaking'
author 'CLUTCH PVP'
description 'Matchmaking central : files 1v1/2v2/5v5, groupes, ELO, anti-ghost, instances'
version '0.9.0'

dependencies {
    'clutch_core', 'clutch_identity', 'clutch_teams', 'clutch_teammatch',
}

shared_scripts {
    '@clutch_core/shared/config.lua',
    'shared/config.lua',
}
server_scripts { 'server/main.lua' }
