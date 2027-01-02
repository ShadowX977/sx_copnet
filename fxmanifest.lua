fx_version 'cerulean'
game 'gta5'

author 'ShadowX'
description 'Compact CopNet Records System (DE / EN / FR / ES)'
version '1.2.0'

ui_page 'html/index.html'

shared_scripts {
    'config.lua',
    'locales.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

files {
    'html/index.html',
    'html/hintergrund.png'
}