fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_killstreak'
author 'CLUTCH PVP'
description 'Récompenses de série de kills (annonces, réinitialisation à la mort)'
version '0.4.0'

dependencies { 'clutch_core' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    'config.lua',
}
client_scripts { 'client/main.lua' }
server_scripts { 'server/main.lua' }
