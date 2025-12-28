-- Otimização em cima do RealisticAirControl by .mur4i
-- contriubição: .reiffps & Gemini

Citizen.CreateThread(function()
    local vehicleClassDisableControl = {
        [0] = true, -- compacts
        [1] = true, -- sedans
        [2] = true, -- SUV's
        [3] = true, -- coupes
        [4] = true, -- muscle
        [5] = true, -- sport classic
        [6] = true, -- sport
        [7] = true, -- super
        [8] = false, -- motorcycle
        [9] = true, -- offroad
        [10] = true, -- industrial
        [11] = true, -- utility
        [12] = true, -- vans
        [13] = false, -- bicycles
        [14] = false, -- boats
        [15] = false, -- helicopter
        [16] = false, -- plane
        [17] = true, -- service
        [18] = true, -- emergency
        [19] = false -- military
    }
    local disableIfFlying = true 

    while cfg.disableaircontrol.toggle do
        local sleep = 1000 -- Padrão: Dormir
        local playerPed = PlayerPedId()

        if IsPedInAnyVehicle(playerPed, false) then
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            
            -- Só precisamos verificar se o veículo está no ar
            if IsEntityInAir(vehicle) then
                local vehicleClass = GetVehicleClass(vehicle)
                
                if vehicleClass and vehicleClassDisableControl[vehicleClass] and (GetPedInVehicleSeat(vehicle, -1) == playerPed) then
                    sleep = 0 -- ACORDA: Estamos no ar e precisamos bloquear teclas rápido
                    
                    if disableIfFlying then
                        DisableControlAction(2, 59, true) -- Disable jump control
                        DisableControlAction(2, 60, true) -- Disable exit vehicle control
                    end
                else
                    sleep = 500 -- No ar, mas veículo permitido (avião/moto)
                end
            else
                sleep = 500 -- Estamos no chão, pode dormir um pouco
            end
        end

        Citizen.Wait(sleep)
    end
end)