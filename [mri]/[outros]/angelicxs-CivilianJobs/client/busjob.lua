----------------------------------------------------------------------
--						Bus Configuration Options					--
--			 The following options can be changed to make your      --
--			  bus job unique and suit your server           		--
----------------------------------------------------------------------

local Bus_Options = {
    Sprite = {
        icon = 513,
        colour = 43,
        name = 'Central de Ônibus',
    },
    Boss = {
        Location = vector4(454.06, -622.56, 28.51, 251.65),
        Model = 'u_m_y_proldriver_01',
        Name = "Carlos",
        tag = "MOTORISTA",
        message = "👋 Olá, me chamo 😃**Carlos Humberto**, mas pode me chamar de **Seu Carlos**.  \nVou te ensinar a como trabalhar aqui na 🚌 empresa de ônibus. É bem simples!  \nTe daremos o veículo de transporte público e você fará a rota que vai estar marcada em seu GPS, parando nos pontos para pegar os cidadãos da nossa cidade. 🚏  \nÉ bem fácil, né?  \nAgora larga mão de preguiça e vai trabalhar! 💼👊"
    },
    Payment = { -- Pays on drop off of NPC
        flatRate = false,
        flatRateAmount = 100,
        DistanceMultiplier = 0.2, -- Only applies if flatRate = false, pays driver based on multiplying distance from pick up to drop off.
    },
    Bus = {
        Types = {
            'bus',
        },
        Spawn = vector4(466.29, -631.3, 28.5, 172.78),
        RouteNames = {
            'Route10',
            'Route21',
            'Route45',
        },
        Routes = { -- All locations are where the NPC would stand for the bus - routes are loosley based off this: https://oyster.ignimgs.com/mediawiki/apis.ign.com/grand-theft-auto-5/2/25/Buses.jpg
            ['Route10'] = {
                vector4(466.06, -633.08, 28.5, 172.78),
                vector4(69.92, -1471.49, 29.29, 240.16),
                vector4(-226.08, -1793.37, 29.67, 214.71),
                vector4(-1071.45, -2566.53, 20.17, 239.76),
                vector4(-1027.37, -2736.93, 20.17, 337.3),
                vector4(-217.53, -1823.81, 30.0, 30.21),
                vector4(55.3, -1539.06, 29.32, 53.44),
                vector4(262.74, -1218.1, 29.45, 270.68),
                vector4(10.83, -952.69, 29.29, 69.94),
                vector4(-142.55, -896.22, 29.25, 69.64),
                vector4(-537.4, -704.43, 33.12, 7.58),
                vector4(-675.21, -250.6, 36.44, 28.56),
                vector4(-337.01, -32.16, 47.65, -248.64),
                vector4(178.57, -215.3, 53.99, 247.51),
                vector4(318.58, -339.14, 47.44, 162.23),
                vector4(176.4, -772.73, 32.04, 159.02),
                vector4(352.28, -707.95, 29.2, 540.69),
                vector4(466.51, -630.31, 28.5, 352.67), 
            },
            ['Route21'] = {
                vector4(1122.34, 357.12, 91.28, 317.46),
                vector4(1299.21, 1227.51, 108.17, 0.89),
                vector4(1301.53, 1446.56, 99.39, 355.3),
                vector4(1095.66, 1983.01, 56.79, 25.8),
                vector4(901.47, 2222.11, 48.54, 63.76),
                vector4(631.95, 2323.23, 50.29, 62.23),
                vector4(365.48, 2639.82, 44.49, 289.44),
                vector4(491.81, 2623.46, 42.88, 279.48),
                vector4(641.62, 2741.47, 41.89, 274.13),
                vector4(954.09, 2689.31, 40.27, 266.06),
                vector4(1461.92, 2718.09, 37.56, 299.69),
                vector4(2055.25, 2990.32, 45.06, 279.86),
                vector4(2001.93, 2607.12, 54.18, 130.77),
                vector4(1799.03, 2281.33, 58.43, 167.71),
                vector4(1736.72, 1813.58, 76.4, 173.54),
                vector4(1513.55, 889.73, 77.2, 151.52), 
                vector4(881.12, 283.4, 86.6, 136.78),
                vector4(710.13, 55.23, 83.85, 145.16),
                vector4(513.16, -110.94, 62.33, 145.61),
                vector4(245.8, -589.45, 42.99, 157.61), 
                vector4(238.7, -858.11, 29.65, 248.31),
                vector4(352.65, -708.09, 29.18, 340.85),
                vector4(464.45, -633.62, 28.5, 253.26),                                                
            },
            ['Route45'] = {
                vector4(-19.2, -542.62, 39.24, 91.24),
                vector4(-109.18, -617.32, 36.07, 160.67),
                vector4(-204.75, -667.74, 33.64, 70.48),
                vector4(-713.34, -647.71, 30.54, 88.69),
                vector4(-1159.85, -818.07, 14.46, 130.63),
                vector4(-2675.97, -29.02, 16.01, 29.7),
                vector4(-2980.04, 404.99, 14.92, 351.75),
                vector4(-3095.85, 1158.81, 20.39, 356.54),
                vector4(-2982.49, 1975.27, 30.83, 343.3),
                vector4(-2729.45, 2248.89, 21.15, 320.94),
                vector4(-2475.73, 3573.96, 14.69, 343.41),
                vector4(-2211.1, 4290.08, 47.88, 329.92),
                vector4(-1529.55, 4953.87, 62.11, 315.96),
                vector4(-1054.6, 5325.6, 45.23, 297.6),
                vector4(-156.62, 6205.49, 31.21, 316.78),
                vector4(162.06, 6517.27, 31.62, 304.85),
                vector4(799.44, 6485.22, 23.77, 264.66),
                vector4(2056.21, 6064.86, 48.9, 22.35), 
                vector4(2560.44, 5255.04, 44.64, 195.06),
                vector4(2821.66, 4147.58, 50.13, 201.56),
                vector4(2786.25, 3442.38, 55.56, 157.57),
                vector4(2004.45, 2609.54, 54.12, 132.09),
                vector4(1684.12, 1454.51, 85.31, 169.63), 
                vector4(1515.05, 889.71, 77.2, 151.72),
                vector4(709.96, 55.61, 83.84, 145.21),
                vector4(510.53, -114.88, 61.69, 150.14), 
                vector4(176.07, -772, 32.02, 160.36),
                vector4(351.51, -711.55, 29.18, 340.19),
                vector4(465.37, -634.1, 28.5, 353.55),                                                                                                              
            },
        },
        DropMakerAllow = true,
        DropMarker = 0,
    },
}

local busPedOptions = {
    'a_f_m_skidrow_01',
    'a_f_m_soucentmc_01',
    'a_f_m_soucent_01',
    'a_f_m_soucent_02',
    'a_f_m_tourist_01',
    'a_f_m_trampbeac_01',
    'a_f_m_tramp_01',
    'a_f_o_genstreet_01',
    'a_f_o_indian_01',
    'a_f_o_ktown_01',
    'a_f_o_salton_01',
    'a_f_o_soucent_01',
    'a_f_o_soucent_02',
    'a_f_y_beach_01',
    'a_f_y_bevhills_01',
    'a_f_y_bevhills_02',
    'a_f_y_bevhills_03',
    'a_f_y_bevhills_04',
    'a_f_y_business_01',
    'a_f_y_business_02',
    'a_f_y_business_03',
    'a_f_y_business_04',
    'a_f_y_eastsa_01',
    'a_f_y_eastsa_02',
    'a_f_y_eastsa_03',
    'a_f_y_epsilon_01',
    'a_f_y_fitness_01',
    'a_f_y_fitness_02',
    'a_f_y_genhot_01',
    'a_f_y_golfer_01',
    'a_f_y_hiker_01',
    'a_f_y_hipster_01',
    'a_f_y_hipster_02',
    'a_f_y_hipster_03',
    'a_f_y_hipster_04',
    'a_f_y_indian_01',
    'a_f_y_juggalo_01',
    'a_f_y_runner_01',
    'a_f_y_rurmeth_01',
    'a_f_y_scdressy_01',
    'a_f_y_skater_01',
    'a_f_y_soucent_01',
    'a_f_y_soucent_02',
    'a_f_y_soucent_03',
    'a_f_y_tennis_01',
    'a_f_y_tourist_01',
    'a_f_y_tourist_02',
    'a_f_y_vinewood_01',
    'a_f_y_vinewood_02',
    'a_f_y_vinewood_03',
    'a_f_y_vinewood_04',
    'a_f_y_yoga_01',
    'g_f_y_ballas_01',
    'ig_barry',
    'ig_bestmen',
    'ig_beverly',
    'ig_car3guy1',
    'ig_car3guy2',
    'ig_casey',
    'ig_chef',
    'ig_chengsr',
    'ig_chrisformage',
    'ig_clay',
    'ig_claypain',
    'ig_cletus',
    'ig_dale',
    'ig_dreyfuss',
    'ig_fbisuit_01',
    'ig_floyd',
    'ig_groom',
    'ig_hao',
    'ig_hunter',
    'csb_prolsec',
    'ig_joeminuteman',
    'ig_josef',
    'ig_josh',
    'ig_lamardavis',
    'ig_lazlow',
    'ig_lestercrest',
    'ig_lifeinvad_01',
    'ig_lifeinvad_02',
    'ig_manuel',
    'ig_milton',
    'ig_mrk',
    'ig_nervousron',
    'ig_nigel',
    'ig_old_man1a',
    'ig_old_man2',
    'ig_oneil',
    'ig_orleans',
    'ig_ortega',
    'ig_paper',
    'ig_priest',
    'ig_prolsec_02',
    'ig_ramp_gang',
    'ig_ramp_hic',
    'ig_ramp_hipster',
    'ig_ramp_mex',
    'ig_roccopelosi',
    'ig_russiandrunk',
    'ig_siemonyetarian',
    'ig_solomon',
    'ig_stevehains',
    'ig_stretch',
    'ig_talina',
    'ig_taocheng',
    'ig_taostranslator',
    'ig_tenniscoach',
    'ig_terry',
    'ig_tomepsilon',
    'ig_tylerdix',
    'ig_wade',
    'ig_zimbor',
    's_m_m_paramedic_01',
    'a_m_m_afriamer_01',
    'a_m_m_beach_01',
    'a_m_m_beach_02',
    'a_m_m_bevhills_01',
    'a_m_m_bevhills_02',
    'a_m_m_business_01',
    'a_m_m_eastsa_01',
    'a_m_m_eastsa_02',
    'a_m_m_farmer_01',
    'a_m_m_fatlatin_01',
    'a_m_m_genfat_01',
    'a_m_m_genfat_02',
    'a_m_m_golfer_01',
    'a_m_m_hasjew_01',
    'a_m_m_hillbilly_01',
    'a_m_m_hillbilly_02',
    'a_m_m_indian_01',
    'a_m_m_ktown_01',
    'a_m_m_malibu_01',
    'a_m_m_mexcntry_01',
    'a_m_m_mexlabor_01',
    'a_m_m_og_boss_01',
    'a_m_m_paparazzi_01',
    'a_m_m_polynesian_01',
    'a_m_m_prolhost_01',
    'a_m_m_rurmeth_01',
}

----------------------------------------------------------------------
--						    Bus Script       						--
--		It is NOT recommended to change any of the following        --
----------------------------------------------------------------------

local PedSpawned = false
local busPedSpawn = false
local busPed = false
local onBus = false
local lastStop = false
local onRoute = false

if Config.BusJobOn then 
    CreateThread(function()
        JobBlip(Bus_Options.Boss.Location, Bus_Options.Sprite.icon, Bus_Options.Sprite.colour, Bus_Options.Sprite.name)
        Job3DText(Bus_Options.Boss.Location, 'angelicxs-CivilianJobs:BusJob:AskForWork', 'angelicxs-CivilianJobs:BusJob:HowTo')
        while true do
            local Pos = GetEntityCoords(PlayerPedId())
            local BusBoss = vector3(Bus_Options.Boss.Location.x, Bus_Options.Boss.Location.y, Bus_Options.Boss.Location.z)
            local Dist = #(Pos - BusBoss)
            if Dist <= 50 and not PedSpawned then
                TriggerEvent('angelicxs-CivilianJobs:MAIN:SpawnBossNPC', Bus_Options.Boss.Model, Bus_Options.Boss.Location, 'angelicxs-CivilianJobs:BusJob:AskForWork', 'angelicxs-CivilianJobs:BusJob:HowTo', ' BusJob.lua', Bus_Options)
                PedSpawned = true
            elseif PedSpawned and Dist > 50 then
                PedSpawned = false
            end
            Wait(2000)
        end
    end)

    RegisterNetEvent('angelicxs-CivilianJobs:BusJob:HowTo', function()
        TriggerEvent('angelicxs-CivilianJobs:Notify', Config.Lang['gen_how_to'], Config.LangType['info'])
        print(Config.Lang['bus_how_to'])
    end)

    RegisterNetEvent('angelicxs-CivilianJobs:BusJob:AskForWork', function()
        if FreeWork or PlayerJob == Config.BusJobName then
            if not MissionVehicle then
                local ChosenBus = Randomizer(Bus_Options.Bus.Types, 'angelicxs-CivilianJobs:BusJob:AskForWork')
                TriggerEvent('angelicxs-CivilianJobs:MAIN:CreateVehicle', ChosenBus, Bus_Options.Bus.Spawn, 'angelicxs-CivilianJobs:BusJob:AskForWork')
                while not DoesEntityExist(MissionVehicle) do
                    Wait(25)
                end
                TriggerEvent('angelicxs-CivilianJobs:BusJob:BeginWork')
            else
                TriggerEvent('angelicxs-CivilianJobs:BusJob:BeginWork')
            end
        else
            TriggerEvent('angelicxs-CivilianJobs:Notify', Config.Lang['wrong_job'], Config.LangType['error'])
        end
    end)

    RegisterNetEvent('angelicxs-CivilianJobs:BusJob:BeginWork', function()
        if MissionVehicle then
            if not onRoute then
                onRoute = true
                local ChosenRouteName = Randomizer(Bus_Options.Bus.RouteNames, 'angelicxs-CivilianJobs:BusJob:BeginWork')
                while not ChosenRouteName do Wait(10) end
                local ChosenRoute = Bus_Options.Bus.Routes[ChosenRouteName]
                TriggerEvent('angelicxs-CivilianJobs:MAIN:RouteMarker', true, ChosenRoute, 'Bus Stop', 'angelicxs-CivilianJobs:BusJob:BeginWork')
                TriggerEvent('angelicxs-CivilianJobs:Notify', Config.Lang['bus_start'], Config.LangType['info'])
                BusRouteManager(ChosenRoute)
            else
                TriggerEvent('angelicxs-CivilianJobs:Notify', Config.Lang['bus_on_route'], Config.LangType['error'])
            end
        else
            print(Config.ErrorCodes['dev'], Config.ErrorCodes['007'], 'angelicxs-CivilianJobs:BusJob:BeginWork')
        end
    end)

    function BusRouteManager(route)
        busPedSpawn = false
        for i = 1, #route do
            while true do
                local sleep = 1100
                local coord = GetEntityCoords(PlayerPedId())
                local safeCoord = vector3(route[i].x, route[i].y, route[i].z)
                local dist = #(coord-safeCoord)
                if dist <= 75 and UsingMissionVehicle() then
                    sleep = 550
                    if not busPedSpawn then
                        SpawnBusPed(route[i])
                    end
                    if dist <= 25 then
                        sleep = 0
                        if Bus_Options.Bus.DropMakerAllow then
                            DrawMarker(Bus_Options.Bus.DropMarker, safeCoord.x, safeCoord.y, (safeCoord.z+2), 0.0, 0.0, 0.0, 0.0, 180.0, 0.0, 2.0, 2.0, 2.0, 100, 200, 50, 255, true, true, 2, 0.0, false, false, false)
                        end
                        if dist <= 15 then
                            if IsVehicleStopped(MissionVehicle) then
                                FreezeEntityPosition(MissionVehicle, true)
                                if onBus then
                                    TriggerEvent('angelicxs-CivilianJobs:Notify', Config.Lang['bus_get_off'], Config.LangType['info'])
                                    GetOffBus(safeCoord, lastStop)
                                    while IsPedInVehicle(busPed, MissionVehicle, true) do
                                        Wait(500)
                                    end
                                else
                                    TriggerEvent('angelicxs-CivilianJobs:Notify', Config.Lang['bus_get_on'], Config.LangType['info'])
                                    GetOnBus(safeCoord)
                                    while GetVehiclePedIsIn(busPed, false) == 0 do
                                        print('esperando')
                                        Wait(500)
                                    end
                                end
                                FreezeEntityPosition(MissionVehicle, false)
                                lastStop = safeCoord
                                break
                            end
                        end
                    end
                end
                Wait(sleep)            
            end
        end    
        onRoute = false
        TriggerEvent('angelicxs-CivilianJobs:MAIN:RouteMarker', false, Bus_Options.Bus.Spawn, 'Bus Terminal', 'BusRouteManager()')
        TriggerEvent('angelicxs-CivilianJobs:Notify', Config.Lang['bus_route_complete'], Config.LangType['success'])
    end

    function SpawnBusPed(coords)
        busPedSpawn = true
        local model = Randomizer(busPedOptions, 'SpawnBusPed()')
        local hash = HashGrabber(model)
        busPed = CreatePed(3, hash, coords.x, coords.y, (coords.z-1), coords.w, false, false)
        FreezeEntityPosition(busPed, true)
        SetEntityInvincible(busPed, true)
        SetBlockingOfNonTemporaryEvents(busPed, true)
        TaskStartScenarioInPlace(busPed,'WORLD_HUMAN_STAND_MOBILE', 0, false)
        SetModelAsNoLongerNeeded(model)
    end

    function GetOnBus(coords)
        if #(coords-GetEntityCoords(PlayerPedId())) > 15 then
            print(Config.ErrorCodes['dev'], Config.ErrorCodes['007'], 'GetOnBus()')
            return
        end
        for i = 1, GetVehicleMaxNumberOfPassengers(MissionVehicle) do
            if IsVehicleSeatFree(MissionVehicle, i) then
                FreezeEntityPosition(busPed, false)
                ClearPedTasksImmediately(busPed)
                TaskEnterVehicle(busPed, MissionVehicle, 5000, i, 2.0, 1, 0)
                onBus = true
                return
            end
        end
        print(Config.ErrorCodes['dev'], Config.ErrorCodes['002'], 'GetOnBus()')
    end

    function GetOffBus(inital, final)
        TaskLeaveVehicle(busPed, MissionVehicle, 0)
        if Bus_Options.Payment.flatRate then
            PaymentFlat(Bus_Options.Payment.flatRateAmount, 'Bus Job - GetOffBus()')
        else
            DistancePayment(inital, final, 'Bus Job - GetOffBus()', Bus_Options.Payment.DistanceMultiplier)
        end
        TaskGoStraightToCoord(busPed, inital.x, inital.y, inital.z, 1.0, -1.0, 0.0, 0.0)
        Wait(5000)
        TaskGoStraightToCoord(busPed, final.x, final.y, final.z, 1.0, -1.0, 0.0, 0.0)
        SetEntityAsNoLongerNeeded(busPed)
        onBus = false
        busPed = nil
        busPedSpawn = false
        exports["cw-rep"]:updateSkill("busdriver", 5)
    end

    AddEventHandler('angelicxs-CivilianJobs:Main:ResetJobs', function()
        if DoesEntityExist(busPed) then
            DeleteEntity(busPed)
        end
        onBus = false
        busPed = nil
        busPedSpawn = false
        onRoute = false
        lastStop = false
    end)
end