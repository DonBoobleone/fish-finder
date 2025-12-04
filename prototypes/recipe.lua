--recipe.lua
data:extend({
    {
        type = "recipe",
        name = "fish-finder",
        enabled = false,
        energy_required = 4,
        ingredients = {
            { type = "item", name = "constant-combinator", amount = 1 },
            { type = "item", name = "display-panel",       amount = 1 },
            { type = "item", name = "barrel",              amount = 4 }
        },
        results = {
            { type = "item", name = "fish-finder", amount = 1 }
        }
    }
})
