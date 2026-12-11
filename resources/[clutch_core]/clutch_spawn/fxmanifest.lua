fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_spawn'
author 'CLUTCH PVP'
description "Spawn automatique au lobby (zone sécurisée) via spawnmanager"
version '0.3.0'

dependencies { 'clutch_core', 'clutch_identity', 'spawnmanager' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    'shared/config.lua',
}
client_scripts { 'client/main.lua' }
