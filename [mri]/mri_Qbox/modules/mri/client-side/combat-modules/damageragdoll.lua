-- Otimizado por Gemini (Evento Nativo = 0.00ms)
-- Cair quando tomar tiro na perna

local BONES = {
	--[[Pelvis]][11816] = true,
	--[[SKEL_L_Thigh]][58271] = true,
	--[[SKEL_L_Calf]][63931] = true,
	--[[SKEL_L_Foot]][14201] = true,
	--[[SKEL_L_Toe0]][2108] = true,
	--[[IK_L_Foot]][65245] = true,
	--[[PH_L_Foot]][57717] = true,
	--[[MH_L_Knee]][46078] = true,
	--[[SKEL_R_Thigh]][51826] = true,
	--[[SKEL_R_Calf]][36864] = true,
	--[[SKEL_R_Foot]][52301] = true,
	--[[SKEL_R_Toe0]][20781] = true,
	--[[IK_R_Foot]][35502] = true,
	--[[PH_R_Foot]][24806] = true,
	--[[MH_R_Knee]][16335] = true,
	--[[RB_L_ThighRoll]][23639] = true,
	--[[RB_R_ThighRoll]][6442] = true,
}

AddEventHandler('gameEventTriggered', function(event, data)
    if event == "CEventNetworkEntityDamage" then
        if not cfg.damageragdoll.toggle then return end
        
        local victim, attacker, victimDied, weapon = table.unpack(data)
        local ped = PlayerPedId()

        -- Verifica se a vítima é o jogador local
        if victim == ped then
            -- Verifica se foi atingido em um osso da perna
            local found, bone = GetPedLastDamageBone(ped)
            if found and BONES[bone] then
                -- Aplica o Ragdoll (cair no chão)
                if not IsEntityDead(ped) then
                    SetPedToRagdoll(ped, 5000, 5000, 0, 0, 0, 0)
                end
            end
        end
    end
end)