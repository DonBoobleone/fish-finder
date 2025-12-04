--- TODO
--- add sonar sound also eveyr 10 sec
--- add sonar wave underwater smoke effect if possible in working_visualisations, otherwise as a scripted create entity smoke -- data stage solution is always preffered.

local hit_effects = require("__base__.prototypes.entity.hit-effects")
local sounds = require("__base__.prototypes.entity.sounds")
local simulations = require("__base__.prototypes.factoriopedia-simulations")

local fish_finder_entity_locally_sourced =
{
    type = "constant-combinator",
    name = "fish-finder",
    icons = {
        { icon = "__base__/graphics/icons/display-panel.png", icon_size = 64, scale = 0.5, shift = { 0, 0 } },
        { icon = "__base__/graphics/icons/fish.png",          icon_size = 64, scale = 0.2, shift = { -5, -4 } },
    },
    flags = { "placeable-neutral", "player-creation" },
    minable = { mining_time = 0.2, result = "fish-finder" },
    max_health = 120,
    corpse = "display-panel-remnants",
    dying_explosion = "display-panel-explosion",
    factoriopedia_simulation = simulations.factoriopedia_display_panel,
    collision_box = { { -0.29, -0.29 }, { 0.29, 0.29 } },
    selection_box = { { -0.5, -0.65 }, { 0.5, 0.5 } },
    collision_mask = { layers = { object = true, train = true, ground_tile = true, lava_tile = true } },
    damaged_trigger_effect = hit_effects.entity(),
    icon_draw_specification = { scale = 0.5, shift = util.by_pixel(0 , -8) },
    radius_visualisation_specification = {
        distance = 16,
        sprite = {
            filename = "__core__/graphics/visualization-logistic-radius.png",
            width = 12,
            height = 12,
            scale = 0.5
        }
    },
    open_sound = sounds.combinator_open,
    close_sound = sounds.combinator_close,
    vehicle_impact_sound = sounds.generic_impact,
    working_sound = sounds.combinator,
    activity_led_light =
    {
        intensity = 0,
        size = 1,
        color = { r = 1.0, g = 1.0, b = 1.0 }
    },

    activity_led_light_offsets =
    {
        { 0.296875,  -0.40625 },
        { 0.25,      -0.03125 },
        { -0.296875, -0.078125 },
        { -0.21875,  -0.46875 }
    },
    activity_led_sprites = {
        north = util.draw_as_glow
            {
                scale = 0.5,
                filename = "__base__/graphics/entity/combinator/activity-leds/constant-combinator-LED-N.png",
                width = 14,
                height = 12,
                shift = util.by_pixel(9, -11.5)
            },
        east = util.draw_as_glow
            {
                scale = 0.5,
                filename = "__base__/graphics/entity/combinator/activity-leds/constant-combinator-LED-E.png",
                width = 14,
                height = 14,
                shift = util.by_pixel(7.5, -0.5)
            },
        south = util.draw_as_glow
            {
                scale = 0.5,
                filename = "__base__/graphics/entity/combinator/activity-leds/constant-combinator-LED-S.png",
                width = 14,
                height = 16,
                shift = util.by_pixel(-9, 2.5)
            },
        west = util.draw_as_glow
            {
                scale = 0.5,
                filename = "__base__/graphics/entity/combinator/activity-leds/constant-combinator-LED-W.png",
                width = 14,
                height = 16,
                shift = util.by_pixel(-7, -15)
            }
    },

    sprites = make_4way_animation_from_spritesheet({
        layers =
        {
            {
                scale = 0.5,
                filename = "__base__/graphics/entity/display-panel/display-panel.png",
                width = 128,
                height = 128
            },
            {
                scale = 0.5,
                filename = "__base__/graphics/entity/display-panel/display-panel-shadow.png",
                width = 128,
                height = 128,
                draw_as_shadow = true
            }
        }
    }),
    circuit_wire_max_distance = 20,
    circuit_wire_connection_points =
    {
        { -- north
            shadow =
            {
                red = util.by_pixel(-4, -7),
                green = util.by_pixel(19, -7)
            },
            wire =
            {
                red = util.by_pixel(-11, -17.5),
                green = util.by_pixel(12, -17.5)
            }
        },
        { -- east
            shadow =
            {
                red = util.by_pixel(26, -1),
                green = util.by_pixel(26, 13)
            },
            wire =
            {
                red = util.by_pixel(15.5, -14),
                green = util.by_pixel(16.6, -0.5)
            }
        },
        { -- south
            shadow =
            {
                red = util.by_pixel(18.5, 16.5),
                green = util.by_pixel(-4, 16.5)
            },
            wire =
            {
                red = util.by_pixel(12, 6),
                green = util.by_pixel(-11, 6)
            }
        },
        { -- west
            shadow =
            {
                red = util.by_pixel(-11.5, 9.5),
                green = util.by_pixel(-11.5, -4)
            },
            wire =
            {
                red = util.by_pixel(-16.5, -0.5),
                green = util.by_pixel(-16.5, -14)
            }
        }
    }
}

data:extend({ fish_finder_entity_locally_sourced })
