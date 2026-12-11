fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_spawn'
author 'CLUTCH PVP'
description "Gestion du spawn initial et du retour lobby (zone sécurisée)"
version '0.1.0'

dependencies { 'clutch_core', 'clutch_identity' }

shared_scripts { 'shared/config.lua' }
client_scripts { 'client/main.lua' }
