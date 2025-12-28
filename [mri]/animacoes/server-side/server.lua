QBCore = exports['qb-core']:GetCoreObject()

RegisterCommand("e", function(source, args)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player and GetEntityHealth(GetPlayerPed(source)) > 100 then
        if args[2] == "friend" then
            local closestPlayer, closestDistance = QBCore.Functions.GetClosestPlayer(source)
            if closestPlayer ~= -1 and closestDistance < 2.0 then
                local targetPed = GetPlayerPed(closestPlayer)
                if GetEntityHealth(targetPed) > 100 and not IsEntityPlayingAnim(targetPed) then
                    local identity = Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname
                    TriggerClientEvent("QBCore:Client:RequestAnim", closestPlayer, source, args[1], identity)
                end
            end
        else
            TriggerClientEvent("emotes", source, args[1])
        end
    end
end, false)

RegisterCommand("e2", function(source, args)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player and GetEntityHealth(GetPlayerPed(source)) > 100 then
        local closestPlayer, closestDistance = QBCore.Functions.GetClosestPlayer() 
        if closestPlayer ~= -1 and closestDistance < 2.0 then
                TriggerClientEvent("emotes", GetPlayerServerId(closestPlayer), args[1]) 
            end
        else
            TriggerClientEvent('QBCore:Notify', source, 'Nenhum jogador próximo.', 'error') 
    end
end, false)

RegisterCommand("e3", function(source, args)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player and GetEntityHealth(GetPlayerPed(source)) > 100 then
        if QBCore.Functions.HasPermission(source, "admin") then
            for _, playerId in pairs(QBCore.Functions.GetPlayers()) do
                TriggerClientEvent("emotes", playerId, args[1])
            end
        end
    end
end, false)

RegisterCommand("cancel_emote", function(source)
    TriggerClientEvent("emotes:cancel", source)
end, false)