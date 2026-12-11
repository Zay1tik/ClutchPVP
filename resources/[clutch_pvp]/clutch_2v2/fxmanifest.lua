fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_2v2'
author 'CLUTCH PVP'
description 'Mode 2v2 par équipe (s appuie sur clutch_teammatch)'
version '0.8.0'

dependencies { 'clutch_core', 'clutch_teammatch', 'clutch_teams' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    'config.lua',
}
server_scripts { 'server/main.lua' }
