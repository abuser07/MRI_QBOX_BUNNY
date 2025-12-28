local QBCore = exports['qb-core']:GetCoreObject()

-- Verifica se o Config foi carregado
if not Config then
    print('[ShiroFy] ERRO: Config não foi carregado! Verifique o fxmanifest.lua')
    return
end

print('[ShiroFy] Config carregado com sucesso')
print('[ShiroFy] API YouTube: ' .. (Config.YouTube.Enabled and 'Habilitada' or 'Desabilitada'))
print('[ShiroFy] Comando: ' .. (Config.Permissions.EnableCommand and '/' .. Config.Permissions.CommandName or 'Desabilitado'))

-- Tabela para armazenar sessões ativas de música
local activeMusicSessions = {}

-- Função para buscar músicas no YouTube
local function SearchYouTube(query, callback)
    if not Config or not Config.YouTube or not Config.YouTube.Enabled then
        print('[ShiroFy] API do YouTube está desabilitada')
        callback({})
        return
    end
    
    if not Config.YouTube.APIKey or Config.YouTube.APIKey == '' then
        print('[ShiroFy] ERRO: Chave da API do YouTube não configurada!')
        callback({})
        return
    end
    
    -- Codifica a query para URL
    local encodedQuery = query:gsub(' ', '+')
    local searchURL = 'https://www.googleapis.com/youtube/v3/search'
    local url = searchURL .. '?part=snippet&type=video&videoCategoryId=10&maxResults=' .. Config.YouTube.MaxSearchResults .. '&q=' .. encodedQuery .. '&key=' .. Config.YouTube.APIKey
    
    if Config.Debug.Enabled then
        print('[ShiroFy] Buscando no YouTube: ' .. query)
    end
    
    PerformHttpRequest(url, function(statusCode, response)
        if statusCode == 200 then
            local success, data = pcall(json.decode, response)
            
            if not success then
                print('[ShiroFy] Erro ao decodificar resposta JSON')
                callback({})
                return
            end
            
            local results = {}
            
            if data and data.items then
                for _, item in ipairs(data.items) do
                    if item.id and item.id.videoId then
                        local thumbnail = item.snippet.thumbnails.medium and item.snippet.thumbnails.medium.url or 
                                        item.snippet.thumbnails.default and item.snippet.thumbnails.default.url or 
                                        'img/default_album.png'
                        
                        table.insert(results, {
                            title = item.snippet.title,
                            artist = item.snippet.channelTitle,
                            videoId = item.id.videoId,
                            thumbnail = thumbnail,
                            url = 'https://www.youtube.com/watch?v=' .. item.id.videoId
                        })
                    end
                end
                
                if Config.Debug.Enabled then
                    print('[ShiroFy] Encontradas ' .. #results .. ' músicas')
                end
            else
                print('[ShiroFy] Nenhum resultado encontrado')
            end
            
            callback(results)
        elseif statusCode == 403 then
            print('[ShiroFy] ERRO 403: Chave da API inválida ou limite de requisições excedido')
            callback({})
        elseif statusCode == 400 then
            print('[ShiroFy] ERRO 400: Requisição inválida')
            callback({})
        else
            print('[ShiroFy] Erro ao buscar no YouTube: ' .. statusCode)
            if Config.Debug.Enabled and response then
                print('[ShiroFy] Resposta: ' .. response)
            end
            callback({})
        end
    end, 'GET')
end

-- Callback para buscar músicas
QBCore.Functions.CreateCallback('ShiroFy:server:searchMusic', function(source, cb, query)
    if not query or query == '' then
        cb({})
        return
    end
    
    SearchYouTube(query, function(results)
        cb(results)
    end)
end)

-- Evento para sincronizar música entre jogadores (rádio 3D)
RegisterNetEvent('ShiroFy:server:syncMusic', function(data)
    local src = source
    
    -- Armazena a sessão ativa
    activeMusicSessions[src] = {
        coords = data.coords,
        musicData = data.musicData,
        isPlaying = data.isPlaying
    }
    
    -- Envia para todos os outros jogadores
    TriggerClientEvent('ShiroFy:client:updateMusic', -1, src, data)
    
    -- Se parou de tocar, remove a sessão
    if not data.isPlaying then
        activeMusicSessions[src] = nil
        TriggerClientEvent('ShiroFy:client:removeSession', -1, src)
    end
end)

-- Remove a sessão quando o jogador desconecta
AddEventHandler('playerDropped', function()
    local src = source
    if activeMusicSessions[src] then
        activeMusicSessions[src] = nil
        TriggerClientEvent('ShiroFy:client:removeSession', -1, src)
    end
end)



-- Aguarda o Config ser carregado e registra o item Boombox
CreateThread(function()
    -- Aguarda o Config estar disponível
    while not Config do
        Wait(100)
    end
    
    -- Registra o item Boombox
    QBCore.Functions.CreateUseableItem(Config.Permissions.ItemName, function(source, item)
        local Player = QBCore.Functions.GetPlayer(source)
        if not Player then return end
        
        -- Verifica permissões de trabalho se configurado
        if #Config.Permissions.AllowedJobs > 0 then
            local hasPermission = false
            for _, job in ipairs(Config.Permissions.AllowedJobs) do
                if Player.PlayerData.job.name == job then
                    hasPermission = true
                    break
                end
            end
            
            if not hasPermission then
                TriggerClientEvent('QBCore:Notify', source, 'Você não tem permissão para usar o Boombox!', 'error')
                return
            end
        end
        
        TriggerClientEvent('ShiroFy:client:useBoombox', source)
        
        if Config.Debug.Enabled then
            print('[ShiroFy] Jogador ' .. source .. ' usou o boombox')
        end
    end)
    
    print('[ShiroFy] Item "' .. Config.Permissions.ItemName .. '" registrado com sucesso')
end)
