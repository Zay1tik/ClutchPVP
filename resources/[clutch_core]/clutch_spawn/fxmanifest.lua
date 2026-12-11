fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_spawn'
author 'CLUTCH PVP'
description "Gestion du spawn initial et du retour lobby (zone sécurisée)"
version '0.1.1'

dependencies { 'clutch_core', 'clutch_identity' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    'shared/config.lua',
}
client_scripts { 'client/main.lua' }
