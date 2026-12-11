fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_lobby'
author 'CLUTCH PVP'
description 'Lobby central : zone sécurisée, armes désactivées, déplacement libre'
version '0.3.0'

dependencies { 'clutch_core', 'clutch_spawn', 'clutch_identity' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    'shared/config.lua',
}
client_scripts { 'client/main.lua' }
server_scripts { 'server/main.lua' }
