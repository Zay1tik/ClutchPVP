fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_weapons'
author 'CLUTCH PVP'
description 'Classes d\'armes, loadouts et restrictions par mode'
version '0.4.0'

dependencies { 'clutch_core' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    'config.lua',
}
client_scripts { 'client/main.lua' }
server_scripts { 'server/main.lua' }
