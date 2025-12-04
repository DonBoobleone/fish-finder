-- item.lua
local item_sounds = require("__base__.prototypes.item_sounds")

data:extend({
    {
        type = "item",
        name = "fish-finder",
        icons = {
            { icon = "__base__/graphics/icons/display-panel.png", icon_size = 64, scale = 0.5,  shift = { 0, 0 } },
            { icon = "__base__/graphics/icons/fish.png",          icon_size = 64, scale = 0.2, shift = { -5, -4 } },
        },
        subgroup = "circuit-network",
        order = "s[display-panel]-z[fish-finder]",
        place_result = "fish-finder",
        stack_size = 20,
        weight = 50 * kg,
        inventory_move_sound = item_sounds.combinator_inventory_move,
        pick_sound = item_sounds.combinator_inventory_pickup,
        drop_sound = item_sounds.combinator_inventory_move,
    }
})
