fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'clutch_hud'
author 'CLUTCH PVP'
description 'HUD compétitif NUI (kills, morts, K/D, série, timer, score) + killfeed + notifications'
version '0.5.0'

dependencies { 'clutch_core' }

shared_scripts {
    '@clutch_core/shared/config.lua',
    'config.lua',
}
client_scripts { 'client/main.lua' }

ui_page 'html/index.html'
files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
}
