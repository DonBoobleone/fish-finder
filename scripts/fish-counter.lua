-- scripts.fish-counter.lua
-- Tracks fish-finder entities and updates their circuit output with fish count every ~10 seconds.

local fish_entity_name = "fish"
local fish_signal_name = "raw-fish"
local radius = 16
local check_interval = 599  -- Approx 10 seconds, prime to avoid stacking with round intervals

-- Load the storage handler utility
local storage_handler_lib = require("__fish-finder__.scripts.storage-handler")
local handler = storage_handler_lib.create_storage_handler {
    entity_name = "fish-finder",
    storage_prefix = "fish_finder"  -- Results in storage.fish_finder_entities
}

-- This disables player interaction on the fish-finder combinator (no GUI, no manual signal changes)
local function lock_fish_finder(entity)
    if entity and entity.name == handler.entity_name then
        entity.operable = false
    end
end

-- Compute and cache the search area for an entity (static, so persists)
local function compute_and_cache_area(data)
    local entity = data.entity
    if not entity or not entity.valid then
        return nil
    end
    local position = entity.position
    local area = {
        { position.x - radius, position.y - radius },
        { position.x + radius, position.y + radius }
    }
    data.area = area
    return area
end

-- Count fish in the (cached) area around the entity
local function count_fish_in_area(data)
    local entity = data.entity
    if not entity or not entity.valid then
        return 0
    end

    local area = data.area
    if not area then
        area = compute_and_cache_area(data)
        if not area then
            return 0
        end
    end

    return entity.surface.count_entities_filtered {
        area = area,
        name = fish_entity_name,
        force = "neutral"
    }
end

-- Update the entity's circuit signal
local function update_fish_signal(entity, fish_count)
    local cb = entity.get_control_behavior()
    if not (cb and cb.valid) then
        return
    end

    if not cb.enabled then
        cb.enabled = true
    end

    local section = cb.get_section(1)
    if not section then
        section = cb.add_section()
        if not section then
            return
        end
    end

    if not section.is_manual then
        return
    end

    if fish_count <= 0 then
        section.clear_slot(1)
        return
    end

    local fish_filter = {
        value = {
            type = "item",
            name = fish_signal_name,
            quality = "normal"
        },
        min = fish_count,
        max = fish_count
    }

    section.set_slot(1, fish_filter)
end

-- Perform fish count and signal update for a single entity
local function check_fish_finder(unit_number, data)
    local entity = data.entity
    if not entity or not entity.valid then return end
    local fish_count = count_fish_in_area(data)
    update_fish_signal(entity, fish_count)
end

-- Global nth tick handler for all fish-finders
local function on_nth_tick(event)
    handler:initialize_storage()
    for unit_number, data in handler:iterate_valid_entities() do
        check_fish_finder(unit_number, data)
    end
end

-- Handle entity creation events
local function on_built(event)
    handler:initialize_storage()
    local entity = event.created_entity or event.entity
    if entity then
        handler:register(entity)
        lock_fish_finder(entity)  -- Lock immediately on build/revive/clone
        -- Cache area on registration (static entities)
        local data = storage[handler.entities_key][entity.unit_number]
        if data then
            compute_and_cache_area(data)
        end
    end
end

-- Handle entity destruction events
local function on_destroyed(event)
    handler:initialize_storage()
    local entity = event.entity
    if entity and entity.name == handler.entity_name then
        handler:unregister(entity.unit_number)
    end
end

-- Lock all existing fish-finders (for init/config changes)
local function lock_all_fish_finders()
    handler:initialize_storage()
    for unit_number, data in handler:iterate_valid_entities() do
        lock_fish_finder(data.entity)
    end
end

-- Cache areas for all existing fish-finders (lazy, but pre-compute on init/config)
local function cache_areas_for_all()
    handler:initialize_storage()
    for unit_number, data in handler:iterate_valid_entities() do
        if not data.area then
            compute_and_cache_area(data)
        end
    end
end

-- Register events
script.on_init(function()
    handler:initialize_storage()
    handler:scan_and_register()
    lock_all_fish_finders()  -- Lock existing ones
    cache_areas_for_all()  -- Pre-cache areas
end)

script.on_configuration_changed(function()
    handler:initialize_storage()
    handler:scan_and_register()
    lock_all_fish_finders()  -- Lock any new/changed ones
    cache_areas_for_all()  -- Pre-cache areas for any new/changed
end)

script.on_event({
    defines.events.on_built_entity,
    defines.events.on_robot_built_entity,
    defines.events.script_raised_built,
    defines.events.script_raised_revive,  -- (revived entities)
    defines.events.on_entity_cloned      -- (cloned entities)
}, on_built)

script.on_event({
    defines.events.on_entity_died,
    defines.events.on_player_mined_entity,
    defines.events.on_robot_mined_entity,
    defines.events.script_raised_destroy
}, on_destroyed)

script.on_nth_tick(check_interval, on_nth_tick)