-- scripts.fish-counter.lua
-- Tracks fish-finder entities and updates their circuit output with fish count every ~10 seconds (rolling).

local fish_entity_name = "fish"
local fish_signal_name = "raw-fish"
local radius = 16
local bucket_count = 60  -- 1-second cycle per entity, spread evenly

-- Load the storage handler utility
local storage_handler_lib = require("__fish-finder__.scripts.storage-handler")
local handler = storage_handler_lib.create_storage_handler {
    entity_name = "fish-finder",
    storage_prefix = "fish_finder"  -- Results in storage.fish_finder_entities
}

local buckets_key = handler.storage_prefix .. "_buckets"  -- storage.fish_finder_buckets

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

-- Rebuild bucket tables from currently valid entities
local function rebuild_buckets()
    storage[buckets_key] = storage[buckets_key] or {}
    local buckets = storage[buckets_key]
    -- Clear all buckets
    for i = 1, bucket_count do
        buckets[i] = buckets[i] or {}
        for k in pairs(buckets[i]) do buckets[i][k] = nil end  -- full clear
    end
    -- Repopulate with valid entities
    for unit_number, data in handler:iterate_valid_entities() do
        local bucket_id = (unit_number % bucket_count) + 1
        buckets[bucket_id][unit_number] = true
    end
end

-- Handle entity creation events
local function on_built(event)
    handler:initialize_storage()
    local entity = event.created_entity or event.entity or event.destination  -- covers built, robot, cloned
    if not entity or entity.name ~= handler.entity_name then return end

    handler:register(entity)
    lock_fish_finder(entity)
    -- Cache area on registration
    local data = storage[handler.entities_key][entity.unit_number]
    if data then
        compute_and_cache_area(data)
    end
    -- Add to bucket
    local bucket_id = (entity.unit_number % bucket_count) + 1
    storage[buckets_key] = storage[buckets_key] or {}
    storage[buckets_key][bucket_id] = storage[buckets_key][bucket_id] or {}
    storage[buckets_key][bucket_id][entity.unit_number] = true
end

-- Handle entity destruction events
local function on_destroyed(event)
    handler:initialize_storage()
    local entity = event.entity
    if not entity or entity.name ~= handler.entity_name then return end

    local unit_number = entity.unit_number
    handler:unregister(unit_number)
    -- Remove from bucket
    local bucket_id = (unit_number % bucket_count) + 1
    if storage[buckets_key] and storage[buckets_key][bucket_id] then
        storage[buckets_key][bucket_id][unit_number] = nil
    end
end

-- Lock all existing fish-finders (for init/config changes)
local function lock_all_fish_finders()
    handler:initialize_storage()
    for unit_number, data in handler:iterate_valid_entities() do
        lock_fish_finder(data.entity)
    end
end

-- Cache areas for all existing fish-finders
local function cache_areas_for_all()
    handler:initialize_storage()
    for unit_number, data in handler:iterate_valid_entities() do
        if not data.area then
            compute_and_cache_area(data)
        end
    end
end

-- Rolling update on every tick (only processes ~1/600th of entities)
script.on_event(defines.events.on_tick, function()
    if not storage[buckets_key] then return end
    local bucket_id = (game.tick % bucket_count) + 1
    local bucket = storage[buckets_key][bucket_id]
    if not bucket then return end

    for unit_number in pairs(bucket) do
        local data = handler:get_valid_data(unit_number)
        if data then
            check_fish_finder(unit_number, data)
        else
            -- Clean up stale bucket entry
            bucket[unit_number] = nil
        end
    end
end)

-- Register events
script.on_init(function()
    handler:initialize_storage()
    handler:scan_and_register()
    lock_all_fish_finders()
    cache_areas_for_all()
    rebuild_buckets()
end)

script.on_configuration_changed(function()
    handler:initialize_storage()
    handler:scan_and_register()
    lock_all_fish_finders()
    cache_areas_for_all()
    rebuild_buckets()
end)

script.on_event({
    defines.events.on_built_entity,
    defines.events.on_robot_built_entity,
    defines.events.script_raised_built,
    defines.events.script_raised_revive,
    defines.events.on_entity_cloned
}, on_built)

script.on_event({
    defines.events.on_entity_died,
    defines.events.on_player_mined_entity,
    defines.events.on_robot_mined_entity,
    defines.events.script_raised_destroy
}, on_destroyed)