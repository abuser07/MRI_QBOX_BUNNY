local QBCore = exports['qb-core']:GetCoreObject()

-- Verifica se o Config foi carregado
if not Config then
    print('[ShiroFy] ERRO: Config não foi carregado! Verifique o fxmanifest.lua')
    return
end

print('[ShiroFy] Sistema iniciado com sucesso')
if Config.Permissions.EnableCommand then
    print('[ShiroFy] Comando /' .. Config.Permissions.CommandName .. ' disponível')
end

-- Variáveis de controle
local isSpotifyOpen = false
local hasBoombox = false
local boomboxObject = nil
local boomboxProp = nil
local isPlaying = false
local currentMusicData = nil
local activeSessions = {} -- Sessões de música 3D de outros jogadores
local boomboxOnGround = false -- Se o boombox está no chão
local boomboxGroundCoords = nil -- Coordenadas do boombox no chão
local boomboxGroundObject = nil -- Objeto do boombox no chão
local boomboxInVehicle = false -- Se o boombox está no veículo (invisível)
local boomboxVehicle = nil -- Veículo onde o boombox está conectado

-- Função para carregar o modelo do boombox
local function LoadModel(model)
    local modelHash = GetHashKey(model)
    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do
        Wait(100)
    end
    return modelHash
end

-- Função para criar o boombox na mão do jogador
local function CreateBoombox()
    if boomboxProp then return end
    
    local playerPed = PlayerPedId()
    local modelHash = LoadModel(Config.Boombox.Model)
    
    boomboxProp = CreateObject(modelHash, 0.30, 0, 0, 0, 260.0, 60.0, true, true, false, true, 1, true)
    AttachEntityToEntity(
        boomboxProp,
        playerPed,
        GetPedBoneIndex(playerPed, Config.Boombox.Bone),
        Config.Boombox.Offset.x, Config.Boombox.Offset.y, Config.Boombox.Offset.z,
        Config.Boombox.Offset.xRot, Config.Boombox.Offset.yRot, Config.Boombox.Offset.zRot,
        true, true, false, true, 1, true
    )
    
    SetModelAsNoLongerNeeded(modelHash)
    boomboxOnGround = false
    
    if Config.Debug.Enabled then
        print('[ShiroFy] Boombox criado e anexado ao jogador')
    end
end

-- Função para remover o boombox da mão
local function RemoveBoombox()
    if boomboxProp then
        DeleteEntity(boomboxProp)
        boomboxProp = nil
    end
end

-- Função para verificar se o jogador está perto do boombox no chão
function IsNearBoombox()
    if not boomboxOnGround or not boomboxGroundCoords then return false end
    
    local playerCoords = GetEntityCoords(PlayerPedId())
    local distance = #(playerCoords - boomboxGroundCoords)
    
    return distance <= Config.Boombox.PlaceDistance
end

-- Função para colocar o boombox no chão (exportada)
function PlaceBoomboxOnGround()
    if not boomboxProp or boomboxOnGround then return end
    
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local heading = GetEntityHeading(playerPed)
    
    -- Remove o boombox da mão
    DeleteEntity(boomboxProp)
    boomboxProp = nil
    
    -- Cria o boombox no chão
    local modelHash = LoadModel(Config.Boombox.Model)
    local groundZ = coords.z - 1.0 + Config.Boombox.GroundOffset
    
    boomboxGroundObject = CreateObject(modelHash, coords.x, coords.y, groundZ, true, true, false)
    PlaceObjectOnGroundProperly(boomboxGroundObject)
    SetEntityHeading(boomboxGroundObject, heading)
    FreezeEntityPosition(boomboxGroundObject, true)
    
    boomboxGroundCoords = GetEntityCoords(boomboxGroundObject)
    boomboxOnGround = true
    
    SetModelAsNoLongerNeeded(modelHash)
    
    if Config.UI.ShowNotifications then
        QBCore.Functions.Notify('Boombox colocado no chão. Pressione G para pegar.', 'success')
    end
    
    if Config.Debug.Enabled then
        print('[ShiroFy] Boombox colocado no chão')
    end
end

-- Função para pegar o boombox do chão (exportada)
function PickupBoomboxFromGround()
    if not boomboxOnGround or not boomboxGroundObject then return end
    
    -- Remove o boombox do chão
    DeleteEntity(boomboxGroundObject)
    boomboxGroundObject = nil
    boomboxGroundCoords = nil
    boomboxOnGround = false
    
    -- Cria o boombox na mão
    CreateBoombox()
    
    if Config.UI.ShowNotifications then
        QBCore.Functions.Notify('Boombox pegado. Pressione G para colocar no chão.', 'success')
    end
    
    if Config.Debug.Enabled then
        print('[ShiroFy] Boombox pegado do chão')
    end
end

-- Função para colocar o boombox no veículo (Bluetooth)
function PlaceBoomboxInVehicle()
    if not boomboxProp or boomboxInVehicle then return end

    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)

    if vehicle == 0 then
        if Config.UI.ShowNotifications then
            QBCore.Functions.Notify('Você precisa estar dentro de um veículo!', 'error')
        end
        return
    end

    -- Remove o boombox da mão (torna invisível)
    DeleteEntity(boomboxProp)
    boomboxProp = nil

    -- Armazena o veículo para referência de posição do som 3D
    boomboxInVehicle = true
    boomboxVehicle = vehicle

    if Config.UI.ShowNotifications then
        QBCore.Functions.Notify('Boombox conectado via Bluetooth no veículo!', 'success')
    end

    if Config.Debug.Enabled then
        print('[ShiroFy] Boombox conectado ao veículo (invisível)')
    end
end

-- Função para pegar o boombox do veículo
function PickupBoomboxFromVehicle()
    if not boomboxInVehicle then return end

    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)

    -- Verifica se está no mesmo veículo
    if vehicle ~= boomboxVehicle then
        if Config.UI.ShowNotifications then
            QBCore.Functions.Notify('Você precisa estar no veículo onde o boombox está!', 'error')
        end
        return
    end

    -- Limpa referências do veículo
    boomboxVehicle = nil
    boomboxInVehicle = false

    -- Cria o boombox na mão (torna visível novamente)
    CreateBoombox()

    if Config.UI.ShowNotifications then
        QBCore.Functions.Notify('Boombox desconectado do veículo!', 'success')
    end

    if Config.Debug.Enabled then
        print('[ShiroFy] Boombox desconectado e voltou para a mão')
    end
end

-- Função para abrir a interface do Spotify
local function OpenSpotify()
    if Config.Permissions.RequireItem and not hasBoombox then
        if Config.UI.ShowNotifications then
            QBCore.Functions.Notify('Você precisa de um Boombox para usar o Spotify!', 'error')
        end
        return
    end
    
    if not isSpotifyOpen then
        isSpotifyOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = "open",
            data = {}
        })
        
        if Config.Debug.Enabled then
            print('[ShiroFy] Interface aberta')
        end
    else
        isSpotifyOpen = false
        SetNuiFocus(false, false)
        SendNUIMessage({
            action = "close"
        })
        
        if Config.Debug.Enabled then
            print('[ShiroFy] Interface fechada')
        end
    end
end

-- Exporta a função para que outros recursos possam chamá-la
exports('OpenSpotify', OpenSpotify)

-- Comando para abrir a interface (não requer item)
if Config.Permissions.EnableCommand then
    RegisterCommand(Config.Permissions.CommandName, function()
        -- Abre a interface sem verificar o item
        if not isSpotifyOpen then
            isSpotifyOpen = true
            SetNuiFocus(true, true)
            SendNUIMessage({
                action = "open",
                data = {}
            })
            
            if Config.Debug.Enabled then
                print('[ShiroFy] Interface aberta via comando /' .. Config.Permissions.CommandName)
            end
        else
            isSpotifyOpen = false
            SetNuiFocus(false, false)
            SendNUIMessage({
                action = "close"
            })
            
            if Config.Debug.Enabled then
                print('[ShiroFy] Interface fechada via comando /' .. Config.Permissions.CommandName)
            end
        end
    end, false)
    
    if Config.Debug.Enabled then
        print('[ShiroFy] Comando /' .. Config.Permissions.CommandName .. ' registrado com sucesso')
    end
end

-- Listener para fechar a interface
RegisterNuiCallback('closeSpotify', function(data, cb)
    isSpotifyOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = "close"
    })
    
    if Config.Debug.Enabled then
        print('[ShiroFy] Interface fechada via NUI')
    end
    
    cb('ok')
end)

-- Listener para quando a música muda
RegisterNuiCallback('trackChange', function(data, cb)
    currentMusicData = data
    isPlaying = data.isPlaying or false
    
    -- Sincroniza com outros jogadores
    local coords = GetEntityCoords(PlayerPedId())
    TriggerServerEvent('ShiroFy:server:syncMusic', {
        coords = coords,
        musicData = data,
        isPlaying = isPlaying
    })
    
    -- Mostra ou esconde o boombox baseado no estado
    if isPlaying then
        if not boomboxOnGround and not boomboxInVehicle then
            CreateBoombox()
        end
    else
        RemoveBoombox()
        -- Remove também do chão se estiver lá
        if boomboxGroundObject then
            DeleteEntity(boomboxGroundObject)
            boomboxGroundObject = nil
            boomboxGroundCoords = nil
            boomboxOnGround = false
        end
        -- Remove também do veículo se estiver lá
        if boomboxInVehicle then
            boomboxVehicle = nil
            boomboxInVehicle = false
        end
    end
    
    cb('ok')
end)

-- Listener para buscar músicas via API
RegisterNuiCallback('searchMusic', function(data, cb)
    QBCore.Functions.TriggerCallback('ShiroFy:server:searchMusic', function(results)
        cb(results)
    end, data.query)
end)

-- Evento para receber atualizações de música de outros jogadores
RegisterNetEvent('ShiroFy:client:updateMusic', function(source, data)
    activeSessions[source] = {
        coords = data.coords,
        musicData = data.musicData,
        isPlaying = data.isPlaying,
        timestamp = GetGameTimer()
    }
end)

-- Evento para remover sessão quando jogador para a música
RegisterNetEvent('ShiroFy:client:removeSession', function(source)
    activeSessions[source] = nil
end)

-- Evento para usar o item boombox
RegisterNetEvent('ShiroFy:client:useBoombox', function()
    hasBoombox = true
    OpenSpotify()
end)

-- Evento para remover o boombox (quando o item é removido)
RegisterNetEvent('ShiroFy:client:removeBoombox', function()
    hasBoombox = false
    RemoveBoombox()
    if isSpotifyOpen then
        OpenSpotify() -- Fecha a interface
    end
end)

-- Thread para controlar a tecla ESC (removida - agora é tratada no NUI)

-- Thread para controlar a tecla G (colocar/pegar boombox) e B (bluetooth)
CreateThread(function()
    while true do
        Wait(0)

        if isPlaying then
            -- Tecla G - Colocar/pegar do chão
            if IsControlJustReleased(0, Config.Boombox.PlaceKey) then -- Tecla G
                if boomboxOnGround then
                    -- Se está no chão, verifica se está perto para pegar
                    if IsNearBoombox() then
                        PickupBoomboxFromGround()
                    else
                        if Config.UI.ShowNotifications then
                            QBCore.Functions.Notify('Você está muito longe do boombox!', 'error')
                        end
                    end
                elseif not boomboxInVehicle then
                    -- Se está na mão, coloca no chão
                    PlaceBoomboxOnGround()
                end
            end

            -- Tecla B - Bluetooth (colocar/pegar do veículo)
            if IsControlJustReleased(0, Config.Boombox.BluetoothKey) then -- Tecla B
                if boomboxInVehicle then
                    -- Se está no veículo, pega de volta
                    PickupBoomboxFromVehicle()
                elseif not boomboxOnGround then
                    -- Se está na mão, coloca no veículo
                    PlaceBoomboxInVehicle()
                end
            end

            -- Desenha texto 3D se o boombox está no chão e o jogador está perto
            if boomboxOnGround and IsNearBoombox() and boomboxGroundCoords then
                local coords = boomboxGroundCoords
                DrawText3D(coords.x, coords.y, coords.z + 0.5, '[G] Pegar Boombox')
            end
        end
    end
end)

-- Função para desenhar texto 3D
function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x, _y)
    local factor = (string.len(text)) / 370
    DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 0, 0, 0, 75)
end

-- Thread para calcular volume 3D de outras sessões e da própria música
CreateThread(function()
    while true do
        Wait(Config.Audio.UpdateInterval)

        local playerCoords = GetEntityCoords(PlayerPedId())

        -- Calcula volume 3D da própria música
        if isPlaying then
            local musicSourceCoords = nil

            if boomboxOnGround and boomboxGroundCoords then
                musicSourceCoords = boomboxGroundCoords
            elseif boomboxInVehicle and boomboxVehicle and DoesEntityExist(boomboxVehicle) then
                musicSourceCoords = GetEntityCoords(boomboxVehicle)
            else
                -- Se está na mão, volume máximo
                musicSourceCoords = playerCoords
            end

            if musicSourceCoords then
                local distance = #(playerCoords - musicSourceCoords)

                if distance <= Config.Audio.MaxDistance then
                    -- Calcula o volume baseado na distância com curva suave
                    local volumeRatio = 1 - (distance / Config.Audio.MaxDistance)
                    local volume = math.max(0, volumeRatio * volumeRatio) * Config.Audio.VolumeMultiplier

                    -- Envia para o NUI para ajustar o volume
                    SendNUIMessage({
                        action = "updateOwnVolume",
                        volume = volume,
                        distance = distance
                    })

                    if Config.Debug.ShowSessions then
                        print(string.format('[ShiroFy] Própria música - Distância: %.2fm - Volume: %.2f', distance, volume))
                    end
                else
                    -- Muito longe, volume zero
                    SendNUIMessage({
                        action = "updateOwnVolume",
                        volume = 0,
                        distance = distance
                    })
                end
            end
        end

        -- Calcula volume 3D de outras sessões
        for source, session in pairs(activeSessions) do
            if session.isPlaying then
                local distance = #(playerCoords - session.coords)

                if distance <= Config.Audio.MaxDistance then
                    -- Calcula o volume baseado na distância com curva suave
                    local volumeRatio = 1 - (distance / Config.Audio.MaxDistance)
                    local volume = math.max(0, volumeRatio * volumeRatio) * Config.Audio.VolumeMultiplier

                    -- Envia para o NUI para ajustar o volume da música 3D
                    SendNUIMessage({
                        action = "update3DVolume",
                        source = source,
                        volume = volume,
                        musicData = session.musicData
                    })

                    if Config.Debug.ShowSessions then
                        print(string.format('[ShiroFy] Sessão %s - Distância: %.2fm - Volume: %.2f', source, distance, volume))
                    end
                else
                    -- Muito longe, remove a sessão
                    SendNUIMessage({
                        action = "remove3DSession",
                        source = source
                    })
                end
            end
        end

        -- Remove sessões antigas
        local currentTime = GetGameTimer()
        for source, session in pairs(activeSessions) do
            if currentTime - session.timestamp > Config.Sync.SessionTimeout then
                activeSessions[source] = nil
                SendNUIMessage({
                    action = "remove3DSession",
                    source = source
                })

                if Config.Debug.Enabled then
                    print('[ShiroFy] Sessão ' .. source .. ' removida por timeout')
                end
            end
        end
    end
end)