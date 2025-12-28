fx_version 'cerulean'
game 'gta5'

name 'Animacoes no estilo vrp'
author 'Baumel'
description 'Sistema de Animações para QBCore'

dependencies {
    'qb-core'  
}

client_scripts {
    'client-side/*.lua'
}

server_scripts {
    'server-side/*.lua'
}

files {
    'stream/*.*' 
}
data_file 'DLC_ITYP_REQUEST' 'stream/*.ytyp'