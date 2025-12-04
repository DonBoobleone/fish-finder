--data-updates.lua
--Add tech to advanced combinators
if data.raw.technology["advanced-combinators"] then
    local effects = data.raw.technology["advanced-combinators"].effects
    table.insert(effects, { type = "unlock-recipe", recipe = "fish-finder" })
end
