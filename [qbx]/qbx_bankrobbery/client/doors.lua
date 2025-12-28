local sharedConfig = require 'config.shared'
local cachedDoors = {
    small = {},
    paleto = nil,
    pacific = nil
}

-- Função auxiliar para usar cache e economizar CPU
local function getDoorObject(coords, model, type, index)
    local obj
    if type == 'small' then
        obj = cachedDoors.small[index]
    elseif type == 'paleto' then
        obj = cachedDoors.paleto
    elseif type == 'pacific' then
        obj = cachedDoors.pacific
    end

    -- Se o objeto existe no cache, retorna ele
    if DoesEntityExist(obj) then
        return obj
    end

    -- Se não existe, busca (operação pesada)
    local radius = (type == 'pacific') and 20.0 or 5.0
    obj = GetClosestObjectOfType(coords.x, coords.y, coords.z, radius, model, false, false, false)

    -- Salva no cache
    if type == 'small' then
        cachedDoors.small[index] = obj
    elseif type == 'paleto' then
        cachedDoors.paleto = obj
    elseif type == 'pacific' then
        cachedDoors.pacific = obj
    end

    return obj
end

local function resetDoor(object, bank)
    if not DoesEntityExist(object) then return end
    local heading = bank.isOpened and bank.heading.open or bank.heading.closed
    SetEntityHeading(object, heading)
end

function ResetBankDoors()
    for k in pairs(sharedConfig.smallBanks) do
        local coords = sharedConfig.smallBanks[k].coords
        local object = getDoorObject(coords, sharedConfig.smallBanks[k].object, 'small', k)
        resetDoor(object, sharedConfig.smallBanks[k])
    end

    local paletoCoords = sharedConfig.bigBanks.paleto.coords
    local paletoObject = getDoorObject(paletoCoords, sharedConfig.bigBanks.paleto.object, 'paleto')
    resetDoor(paletoObject, sharedConfig.bigBanks.paleto)

    local pacificCoords = sharedConfig.bigBanks.pacific.coords[2]
    local pacificObject = getDoorObject(pacificCoords, sharedConfig.bigBanks.pacific.object, 'pacific')
    resetDoor(pacificObject, sharedConfig.bigBanks.pacific)
end

function OpenFleecaDoor(bankId)
    local object = getDoorObject(sharedConfig.smallBanks[bankId].coords, sharedConfig.smallBanks[bankId].object, 'small', bankId)
    local entHeading = sharedConfig.smallBanks[bankId].heading.closed
    if object ~= 0 then
        CreateThread(function()
            while entHeading ~= sharedConfig.smallBanks[bankId].heading.open do
                SetEntityHeading(object, entHeading - 10)
                entHeading -= 0.5
                Wait(10)
            end
        end)
    end
end

function OpenPacificDoor()
    local object = getDoorObject(sharedConfig.bigBanks.pacific.coords[2], sharedConfig.bigBanks.pacific.object, 'pacific')
    local entHeading = sharedConfig.bigBanks.pacific.heading.closed
    if object ~= 0 then
        CreateThread(function()
            while entHeading > sharedConfig.bigBanks.pacific.heading.open do
                SetEntityHeading(object, entHeading - 10)
                entHeading -= 0.5
                Wait(10)
            end
        end)
    end
end

function OpenPaletoDoor()
    local object = getDoorObject(sharedConfig.bigBanks.paleto.coords, sharedConfig.bigBanks.paleto.object, 'paleto')
    if object ~= 0 then
        SetEntityHeading(object, sharedConfig.bigBanks.paleto.heading.open)
    end
end

RegisterNetEvent('qbx_bankrobbery:client:ClearTimeoutDoors', function()
    local paletoObject = getDoorObject(sharedConfig.bigBanks.paleto.coords, sharedConfig.bigBanks.paleto.object, 'paleto')
    if paletoObject ~= 0 then
        SetEntityHeading(paletoObject, sharedConfig.bigBanks.paleto.heading.closed)
    end
    
    local pacificObject = getDoorObject(sharedConfig.bigBanks.pacific.coords[2], sharedConfig.bigBanks.pacific.object, 'pacific')
    if pacificObject ~= 0 then
        SetEntityHeading(pacificObject, sharedConfig.bigBanks.pacific.heading.closed)
    end

    for k in pairs(sharedConfig.bigBanks.pacific.lockers) do
        sharedConfig.bigBanks.pacific.lockers[k].isBusy = false
        sharedConfig.bigBanks.pacific.lockers[k].isOpened = false
    end
    for k in pairs(sharedConfig.bigBanks.paleto.lockers) do
        sharedConfig.bigBanks.paleto.lockers[k].isBusy = false
        sharedConfig.bigBanks.paleto.lockers[k].isOpened = false
    end
    sharedConfig.bigBanks.paleto.isOpened = false
    sharedConfig.bigBanks.pacific.isOpened = false
end)

-- Loop otimizado: usa cache e roda a cada 2 segundos (suficiente para portas estáticas)
CreateThread(function()
    while true do
        local sleep = 2000 
        local pos = GetEntityCoords(cache.ped)
        local paletoDist = #(pos - sharedConfig.bigBanks.paleto.coords)
        local pacificDist = #(pos - sharedConfig.bigBanks.pacific.coords[2])

        if paletoDist < 20 then
            local object = getDoorObject(sharedConfig.bigBanks.paleto.coords, sharedConfig.bigBanks.paleto.object, 'paleto')
            if object ~= 0 then
                local heading = sharedConfig.bigBanks.paleto.isOpened and sharedConfig.bigBanks.paleto.heading.open or sharedConfig.bigBanks.paleto.heading.closed
                SetEntityHeading(object, heading)
            end
        end

        if pacificDist < 60 then
            local object = getDoorObject(sharedConfig.bigBanks.pacific.coords[2], sharedConfig.bigBanks.pacific.object, 'pacific')
            if object ~= 0 then
                local heading = sharedConfig.bigBanks.pacific.isOpened and sharedConfig.bigBanks.pacific.heading.open or sharedConfig.bigBanks.pacific.heading.closed
                SetEntityHeading(object, heading)
            end
        end
        Wait(sleep)
    end
end)