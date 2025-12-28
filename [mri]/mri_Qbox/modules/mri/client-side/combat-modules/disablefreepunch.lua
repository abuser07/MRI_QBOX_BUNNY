-- Citizen.CreateThread(function()
--     while cfg.disablefreepunch.toggle do
--         local delay = 1000

--         -- Verifica se o jogador está segurando o botão direito do mouse
--         if not IsAimCamActive() then -- Botão direito do mouse
--             DisablePlayerFiring(PlayerId())
--             delay = 0
--         end
--         Citizen.Wait(delay)
--     end
-- end)
-- Otimizado por Gemini
Citizen.CreateThread(function()
    while cfg.disablefreepunch.toggle do
        local sleep = 1000 -- Padrão: Dormir 1 segundo
        local ped = PlayerPedId()
        
        -- Só verifica se estiver armado (IsPedArmed 4 = Armas de fogo, 1 = Melee se quiser incluir)
        if IsPedArmed(ped, 4) then
            -- Se estiver armado e NÃO estiver mirando, bloqueia o tiro
            if not IsAimCamActive() then 
                DisablePlayerFiring(PlayerId(), true)
                sleep = 0 -- Precisa ser 0 para bloquear o frame atual
            else
                sleep = 200 -- Se estiver mirando, pode relaxar a checagem
            end
        end
        
        Citizen.Wait(sleep)
    end
end)