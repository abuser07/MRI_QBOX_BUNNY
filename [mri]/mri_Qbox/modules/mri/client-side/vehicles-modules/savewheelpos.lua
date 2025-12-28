-- Otimizado por Gemini
-- from md_savewheelpos
-- contribuição: .reiffps

Citizen.CreateThread(function()
    local angle = 0.0
    local speed = 0.0
    
    while cfg.savewheelpos.toggle do
        local sleep = 1000 -- Começa dormindo
        local ped = PlayerPedId()

        -- Só roda a lógica se estiver em um veículo
        if IsPedInAnyVehicle(ped, false) then
            sleep = 0 -- Acorda o script
            
            local veh = GetVehiclePedIsUsing(ped)
            if DoesEntityExist(veh) then
                local tangle = GetVehicleSteeringAngle(veh)
                if tangle > 10.0 or tangle < -10.0 then
                    angle = tangle
                end
                
                speed = GetEntitySpeed(veh)
                local vehicle = GetVehiclePedIsIn(ped, true)
                
                -- Se o carro estiver quase parado e motor desligado
                if speed < 0.1 and DoesEntityExist(vehicle) and not GetIsTaskActive(ped, 151) and not GetIsVehicleEngineRunning(vehicle) then
                    SetVehicleSteeringAngle(vehicle, angle)
                end
            end
        end
        
        Citizen.Wait(sleep)
    end
end)