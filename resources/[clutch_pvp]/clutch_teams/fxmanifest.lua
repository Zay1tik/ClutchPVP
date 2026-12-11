fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_teams'
author 'CLUTCH PVP'
description 'Parties / équipes : création, invitations, chef, rejoindre/quitter'
version '0.8.0'

dependencies { 'clutch_core', 'clutch_identity' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    'shared/config.lua',
}
server_scripts { 'server/main.lua' }
