function RegisterRecycleTargets()
    local models = {}

    for model, _ in pairs(Config.Pickups) do
        models[#models + 1] = model
        print("Registered recycle prop:", model)
    end

    exports.ox_target:addModel(models, {
        {
            name = "pickup_recycle_prop",
            icon = "fa-solid fa-hand",
            label = "Pick Up",
            distance = 2.0,

            canInteract = function(entity)
                if not entity then return false end
                local model = GetEntityModel(entity)
                return Config.Pickups[model] ~= nil
            end,

            onSelect = function(data)
                local entity = data.entity
                if not entity then return end

                local model = GetEntityModel(entity)
                local netId = NetworkGetNetworkIdFromEntity(entity)
                
                print("Picking up model:", model, "netId:", netId)

                -- Store the entity reference for deletion
                lastInteractedEntity = entity

                -- If netId is 0, try to get a different approach or delete immediately
                if netId == 0 then
                    print("Entity has no network ID, attempting to delete immediately")
                    TriggerServerEvent("recyle:givePropItem", model, nil)
                else
                    TriggerServerEvent("recyle:givePropItem", model, netId)
                end
            end
        }
    })
end

CreateThread(function()
    RegisterRecycleTargets()
end)

RegisterCommand("recycle_addprop", function(_, args)
    local item = args[1]
    if not item then
        print("/recycle_addprop itemname")
        return
    end

    local hit, entity = GetEntityPlayerIsFreeAimingAt(PlayerId())
    if not hit then
        print("Aim at prop first")
        return
    end

    local model = GetEntityModel(entity)
    TriggerServerEvent("recyle:adminAddProp", model, item)
end)

RegisterCommand("recycle_removeprop", function()
    local hit, entity = GetEntityPlayerIsFreeAimingAt(PlayerId())
    if not hit then
        print("Aim at prop first")
        return
    end

    local model = GetEntityModel(entity)
    TriggerServerEvent("recyle:adminRemoveProp", model)
end)

RegisterNetEvent("recyle:registerNewProp", function(model)
    print("Live registered recycle prop:", model)

    exports.ox_target:addModel({ model }, {
        {
            name = "pickup_recycle_prop",
            icon = "fa-solid fa-hand",
            label = "Pick Up",
            distance = 2.0,

            onSelect = function(data)
                local entity = data.entity
                if not entity then return end

                local model = GetEntityModel(entity)
                local netId = NetworkGetNetworkIdFromEntity(entity)
                TriggerServerEvent("recyle:givePropItem", model, netId)
            end
        }
    })
end)

RegisterNetEvent("recyle:givePropItem", function(model, netId)
    local entity = NetworkGetEntityFromNetworkId(netId)
    if entity then
        DeleteEntity(entity)
    end
end)

RegisterNetEvent("recyle:deleteProp", function(netId)
    local entity = NetworkGetEntityFromNetworkId(netId)
    if entity then
        DeleteEntity(entity)
    end
end)

local lastInteractedEntity = nil

RegisterNetEvent("recyle:deletePropByModel", function(model)
    -- First try to delete the last interacted entity directly
    if lastInteractedEntity and DoesEntityExist(lastInteractedEntity) then
        local entityModel = GetEntityModel(lastInteractedEntity)
        if entityModel == model then
            print("Deleting last interacted entity directly")
            SetEntityAsMissionEntity(lastInteractedEntity, true, true)
            DeleteEntity(lastInteractedEntity)
            lastInteractedEntity = nil
            return
        end
    end
    
    -- Fallback: Find and delete ALL props with this model within range
    local playerCoords = GetEntityCoords(PlayerPedId())
    local handle, entity = FindFirstObject()
    local success = false
    local deletedCount = 0
    local maxDistance = 10.0 -- Increased search radius
    
    repeat
        if entity ~= 0 then
            local entityModel = GetEntityModel(entity)
            local entityCoords = GetEntityCoords(entity)
            local distance = #(playerCoords - entityCoords)
            
            if entityModel == model and distance < maxDistance then
                -- Try multiple deletion methods
                local netId = NetworkGetNetworkIdFromEntity(entity)
                if netId and netId > 0 then
                    -- Try network deletion first
                    DeleteEntity(entity)
                    NetworkRequestControlOfEntity(entity)
                else
                    -- Force local deletion
                    SetEntityAsMissionEntity(entity, true, true)
                    DeleteEntity(entity)
                end
                
                deletedCount = deletedCount + 1
                print("Deleted prop by model:", model, "distance:", distance, "netId:", netId)
            end
        end
        success, entity = FindNextObject(handle)
    until not success
    
    EndFindObject(handle)
    
    print("Total props deleted:", deletedCount, "for model:", model)
    
    if deletedCount == 0 then
        print("No props found to delete by model:", model)
    end
end)