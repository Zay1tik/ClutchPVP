fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_stats'
author 'CLUTCH PVP'
description 'Statistiques persistantes (K/D, victoires, temps) et accès cache'
version '0.4.0'

dependencies { 'clutch_core', 'clutch_identity' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    '@clutch_core/shared/utils.lua',
}
server_scripts { 'server/main.lua' }
