-- -- Desativar o rolas (Contribuição: .reiffps)
-- Citizen.CreateThread(function()
-- 	while cfg.disablecombatroll.toggle do
-- 		Citizen.Wait(5)
-- 		if IsPedArmed(GetPlayerPed(-1), 4 | 2) and IsControlPressed(0, 25) then
-- 			DisableControlAction(0, 22, true)
-- 		end
-- 	end
-- end)
-- Otimizado por Gemini
Citizen.CreateThread(function()
	while cfg.disablecombatroll.toggle do
		local sleep = 1000 -- Começa dormindo
        local ped = PlayerPedId()

        -- Verifica se está armado com arma de fogo (4) ou explosivos (2)
		if IsPedArmed(ped, 4 | 2) then
            sleep = 200 -- Acorda mas não corre
            
            -- Só precisa bloquear o rolamento (Espaço/22) se estiver mirando (Botão Direito/25)
            if IsControlPressed(0, 25) then
                DisableControlAction(0, 22, true)
                sleep = 0 -- Bloqueio exige Wait(0)
            end
		end
        
        Citizen.Wait(sleep)
	end
end)