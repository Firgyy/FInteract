fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'LfInteract'
author 'Firgyy'
version '2.0.0'

escrow_ignore {
    'client/*.lua',
    'shared/settings.lua',
    'assets/**/*.png'
}

files {
    'client/interactions.lua',
    'client/utils.lua',
    'shared/settings.lua',
    'assets/**/*.png'
}

shared_scripts {
    '@ox_lib/init.lua',
}

client_scripts {
    'client/textures.lua',
    'client/main.lua',
}

dependency 'ox_lib'
