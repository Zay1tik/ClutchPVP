fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_identity'
author 'CLUTCH PVP'
description "Identification sécurisée du joueur (license) et chargement du profil"
version '0.1.0'

dependencies { 'clutch_core', 'oxmysql' }

shared_scripts { 'shared/config.lua' }
client_scripts { 'client/main.lua' }
server_scripts { 'server/main.lua' }
