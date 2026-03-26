# 🔄 Recyle Pickup System

A robust FiveM resource for picking up and managing recyclable items with ox_inventory integration. This system allows players to interact with various props throughout the world to collect recyclable materials.

## 🌟 Features

- **Smart Prop Detection**: Automatically detects and registers recyclable props
- **Inventory Integration**: Seamless integration with ox_inventory
- **Network-Synced**: Works with both networked and non-networked entities
- **Admin Commands**: Easy prop management for administrators
- **Dynamic Registration**: Add new recyclable props on the fly
- **Robust Error Handling**: Comprehensive logging and error management
- **Optimized Performance**: Efficient entity management and cleanup

## 📋 Requirements

- **Qbox Framework** (or compatible FiveM server)
- **ox_inventory** - For inventory management
- **ox_target** - For interaction system
- **ox_lib** - For notifications and utilities

## 🚀 Installation

1. **Download or clone** this resource to your server's `resources` folder
2. **Ensure** the resource in your `server.cfg`:
   ```lua
   ensure recycle_pickup_test
   ```
3. **Restart** your server or start the resource manually

## 🎮 Usage

### For Players

1. **Approach** any registered recyclable prop
2. **Press E** (or your interaction key) when the prompt appears
3. **Receive** the corresponding item in your inventory
4. **Watch** as the prop disappears after successful pickup

### Available Items

| Prop Model | Item Name | Description |
|------------|-----------|-------------|
| `1298403575` | `recycle_barrel` | Old Barrel |
| `-580107888` | `recyle_scrap` | Scrap Metal |
| `780047980` | `recycle_cardboard` | Cardboard |
| `prop_ld_can_01` | `recycle_can` | Metal Can |

### For Administrators

#### Add New Recyclable Prop
```
/recycle_addprop itemname
```
*Aim at the prop you want to register and use the command with the desired item name*

#### Remove Recyclable Prop
```
/recycle_removeprop
```
*Aim at the prop you want to unregister*

#### Test Item Addition
```
/test_add_scrap
```
*Directly adds a scrap item to your inventory for testing*

## ⚙️ Configuration

### Configuring Pickups

Edit `config.lua` to add or modify recyclable props:

```lua
Config.Pickups = {
    [prop_model_hash] = {
        item = 'item_name',
        label = 'Pick Up Label'
    }
}
```

### Adding New Items

1. **Define your item** in `ox_inventory/data/items.lua`:
```lua
['your_item_name'] = {
    label = 'Item Display Name',
    weight = 1,
    stack = true,
    close = true
}
```

2. **Add the prop mapping** in `config.lua`:
```lua
[your_prop_model] = {
    item = 'your_item_name',
    label = 'Pick Up Your Item'
}
```

## 🔧 Technical Details

### Event System

The system uses a comprehensive event-based architecture:

- **`recyle:givePropItem`** - Main pickup event (server-side)
- **`recyle:deleteProp`** - Networked prop deletion
- **`recyle:deletePropByModel`** - Local prop deletion for non-networked entities
- **`recyle:adminAddProp`** - Admin prop registration
- **`recyle:adminRemoveProp`** - Admin prop removal
- **`recyle:registerNewProp`** - Dynamic prop registration

### Prop Deletion Logic

The system intelligently handles prop deletion:

1. **Networked Props**: Uses network ID for synchronized deletion
2. **Non-Networked Props**: Uses proximity-based model matching
3. **Fallback System**: Multiple deletion methods ensure reliability
4. **Entity Storage**: Maintains reference to last interacted entity

### Error Handling

- Comprehensive logging for debugging
- Graceful handling of missing network IDs
- Inventory capacity validation
- Entity existence verification

## 🐛 Troubleshooting

### Common Issues

**Props not disappearing:**
- Check console logs for deletion attempts
- Verify prop model is registered in config
- Ensure player has inventory space

**Items not adding to inventory:**
- Verify item exists in ox_inventory configuration
- Check player's inventory capacity
- Review server logs for error messages

**Network ID warnings:**
- These are normal for non-networked props
- System automatically handles these cases
- Props will still be deleted successfully

### Debug Commands

Use these commands for troubleshooting:

```lua
-- Check if item exists in inventory
exports.ox_inventory:GetItem('recyle_scrap')

-- Test direct item addition
/test_add_scrap

-- View current configuration
print(json.encode(Config.Pickups))
```

## 🔄 Updates & Changelog

### Version 1.0.0
- Initial release
- Basic prop pickup functionality
- ox_inventory integration
- Admin command system
- Network and local entity handling

### Recent Improvements
- Enhanced prop deletion logic
- Better error handling and logging
- Improved network ID management
- Optimized entity searching

## 🤝 Contributing

1. **Fork** the repository
2. **Create** a feature branch
3. **Make** your changes
4. **Test** thoroughly
5. **Submit** a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

If you encounter any issues:

1. **Check** the troubleshooting section above
2. **Review** your server console logs
3. **Verify** all dependencies are properly installed
4. **Create** an issue with detailed information about your problem

## 🙏 Acknowledgments

- **ox_inventory** team for the excellent inventory system
- **ox_target** team for the interaction framework
- **ox_lib** team for utility functions
- **FiveM community** for inspiration and feedback

---

**Made with ❤️ for the FiveM community**
