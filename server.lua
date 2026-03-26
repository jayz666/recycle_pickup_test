RegisterNetEvent("recyle:givePropItem", function(model, netId)
    local src = source

    print("Server received pickup model:", model)

    local data = Config.Pickups[model]
    if not data then
        print("Model not registered:", model)
        return
    end

    local item = data.item
    if not item then
        print("No item configured for model:", model)
        return
    end

    print("Giving item:", item)
    
    -- Debug: Check if item exists in ox_inventory
    local itemData = exports.ox_inventory:GetItem(item)
    print("Item data for", item, ":", json.encode(itemData))
    
    -- Check CanCarryItem properly
    if not exports.ox_inventory:CanCarryItem(src, item, 1) then
        print("Cannot carry item:", item)
        
        -- Get player's current inventory info for debugging
        local inventory = exports.ox_inventory:Inventory(src)
        if inventory then
            print("Player current weight:", inventory.weight or "unknown")
            print("Player max weight:", inventory.maxWeight or "unknown")
            print("Player inventory items:", json.encode(inventory.items))
        end
        
        -- Try to notify the player
        TriggerClientEvent('ox_lib:notify', src, {
            type = 'error',
            description = 'Cannot carry ' .. item .. ' - inventory full!'
        })
        return
    end

    local success = exports.ox_inventory:AddItem(src, item, 1)

    if not success then
        print("AddItem failed:", item)
        TriggerClientEvent('ox_lib:notify', src, {
            type = 'error',
            description = 'Failed to add ' .. item
        })
        return
    end

    print("Successfully gave item:", item)
    TriggerClientEvent('ox_lib:notify', src, {
        type = 'success',
        description = 'Picked up ' .. item
    })
    
    -- Delete the prop only after successfully adding the item
    if netId and netId > 0 then
        TriggerClientEvent('recyle:deleteProp', src, netId)
        print("Triggered prop deletion for netId:", netId)
    elseif netId == 0 then
        -- For props with no network ID, we need a different approach
        -- Tell the client to delete the prop they just interacted with
        TriggerClientEvent('recyle:deletePropByModel', src, model)
        print("Triggered prop deletion by model:", model)
    end
end)

RegisterNetEvent("recyle:adminAddProp", function(model, item)
    local src = source

    Config.Pickups[model] = {
        item = item,
        label = "Pick Up"
    }

    print(("Admin %s added recycle prop %s -> %s"):format(src, model, item))
    TriggerClientEvent("recyle:registerNewProp", -1, model)
end)

RegisterNetEvent("recyle:adminRemoveProp", function(model)
    local src = source

    Config.Pickups[model] = nil
    print(("Admin %s removed recycle prop %s"):format(src, model))
end)

RegisterCommand("test_add_scrap", function(source)
    local src = source
    print("Test: Trying to add recycle_scrap directly...")
    
    local success = exports.ox_inventory:AddItem(src, 'recyle_scrap', 1)
    if success then
        print("Test: Successfully added recycle_scrap")
        TriggerClientEvent('ox_lib:notify', src, {
            type = 'success',
            description = 'Test: Added recycle_scrap'
        })
    else
        print("Test: Failed to add recycle_scrap")
        TriggerClientEvent('ox_lib:notify', src, {
            type = 'error',
            description = 'Test: Failed to add recycle_scrap'
        })
    end
end)