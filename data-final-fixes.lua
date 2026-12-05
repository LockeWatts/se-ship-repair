local config = require("config")
local shared = require("shared")

-- Each stage costs a share of what its parts would cost to craft with the crude
-- recipes, as those stand after every other mod has adjusted them. The crude recipes
-- are used because the repair has to be possible before space-era materials exist.
-- That cost is split into equal steps, and the stage's recipe is one step.
local counts = shared.build_layout().counts

local part_of_item = {}
for part, item in pairs(shared.parts) do part_of_item[item] = part end

-- Adds the item ingredients needed for `amount` of a part to `totals`. Parts made
-- from other parts (a gate contains a wall) are broken down further. Fluids are left
-- out: the repair site takes items only.
local function add_cost(item_name, amount, totals, depth)
  local recipe = data.raw.recipe[shared.crude_name(item_name)] or data.raw.recipe[item_name]
  if not recipe then return end
  local yield = 1
  for _, result in pairs(recipe.results or {}) do
    if (result.name or result[1]) == item_name then yield = result.amount or result[2] or 1 end
  end
  for _, ingredient in pairs(recipe.ingredients or {}) do
    local name = ingredient.name or ingredient[1]
    local count = (ingredient.amount or ingredient[2] or 1) * amount / yield
    if (ingredient.type or "item") == "item" then
      if part_of_item[name] and depth < 4 then
        add_cost(name, count, totals, depth + 1)
      else
        totals[name] = (totals[name] or 0) + count
      end
    end
  end
end

-- Rounds a per-step amount to a tidy number: down to a multiple of 5 from 10 upward,
-- to the nearest whole number below that, and nothing at all under a half.
local function tidy(amount)
  if amount >= 10 then return math.floor(amount / 5) * 5 end
  if amount >= 0.5 then return math.floor(amount + 0.5) end
  return 0
end

-- Joules in an energy string such as "2MJ".
local function joules(text)
  local number, prefix = string.match(text or "", "^([%d%.]+)([kMGT]?)J$")
  local scale = { [""] = 1, k = 1e3, M = 1e6, G = 1e9, T = 1e12 }
  return number and tonumber(number) * scale[prefix] or 0
end

-- The starting fuel, as the item it is made from. It is new rather than salvaged, so
-- it is charged in full, in the last stage.
local function fuel_cost()
  local fluid, recipe = data.raw.fluid[shared.fuel], data.raw.recipe[shared.fuel_recipe]
  if not (fluid and recipe) then return {} end
  local storehouse, tank = data.raw.container[shared.parts.storehouse], data.raw["storage-tank"][shared.parts.tank]
  local cargo = {
    slots = storehouse and storehouse.inventory_size,
    tank_volume = tank and tank.fluid_box and tank.fluid_box.volume,
  }
  local fuel = shared.round_trip_fuel(counts, config.se_launch.default_radius, joules(fluid.fuel_value), cargo, config.se_launch, config.fuel_margin)
  local made = 0
  for _, result in pairs(recipe.results or {}) do
    if result.name == shared.fuel then made = result.amount or 0 end
  end
  local cost = {}
  for _, ingredient in pairs(recipe.ingredients or {}) do
    if (ingredient.type or "item") == "item" and made > 0 then
      cost[ingredient.name] = (ingredient.amount or 1) * fuel / made
    end
  end
  return cost
end

for stage, parts in ipairs(shared.stage_parts) do
  local totals = {}
  for _, part in ipairs(parts) do
    add_cost(shared.parts[part], counts[part], totals, 0)
  end
  if not config.full_price_stages[stage] then
    for name, amount in pairs(totals) do totals[name] = amount * config.salvage_factor end
  end
  if stage == shared.propulsion_stage then
    for name, amount in pairs(fuel_cost()) do totals[name] = (totals[name] or 0) + amount end
  end
  for _, part in ipairs(shared.stage_items[stage] or {}) do
    local item = shared.parts[part]
    totals[item] = (totals[item] or 0) + counts[part]
  end

  local names = {}
  for name in pairs(totals) do table.insert(names, name) end
  table.sort(names)

  local steps = config.stage_steps[stage]
  local ingredients = {}
  for _, name in ipairs(names) do
    local override = config.step_overrides[stage] and config.step_overrides[stage][name]
    local amount = override or math.min(65535, tidy(totals[name] / steps))
    if amount > 0 then table.insert(ingredients, { type = "item", name = name, amount = amount }) end
  end

  local recipe = data.raw.recipe[shared.recipe_names[stage]]
  if recipe and #ingredients > 0 then recipe.ingredients = ingredients end
end
