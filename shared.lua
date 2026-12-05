-- Names and the repaired ship's layout, used by both the data stage and the runtime script.
local shared = {}

shared.prefix = "sesr-"
shared.wreck_name = "crash-site-spaceship"
shared.category = shared.prefix .. "ship-repair"
shared.tech_name = shared.prefix .. "spaceship-repair"

shared.stage_keys = { "hull", "systems", "propulsion", "outfitting" }
shared.site_names, shared.recipe_names = {}, {}
for index, key in ipairs(shared.stage_keys) do
  shared.site_names[index] = shared.prefix .. "repair-site-" .. key
  shared.recipe_names[index] = shared.prefix .. "repair-" .. key
end
shared.final_stage = #shared.stage_keys
-- Stages from this one on wait for the Spaceship repair technology, and show where the
-- finished ship will stand. The starting fuel is charged in this stage.
shared.propulsion_stage = 3

-- The crude counterpart of one of Space Exploration's recipes or technologies:
-- "se-spaceship-floor" -> "sesr-crude-spaceship-floor".
function shared.crude_name(name)
  return shared.prefix .. "crude-" .. (string.gsub(name, "^se%-", ""))
end

-- Space Exploration prototypes the repaired ship is made of.
shared.floor_tile = "se-spaceship-floor"
shared.parts = {
  floor = "se-spaceship-floor",
  wall = "se-spaceship-wall",
  gate = "se-spaceship-gate",
  console = "se-spaceship-console",
  engine = "se-spaceship-rocket-engine",
  tank = "se-spaceship-rocket-booster-tank",
  substation = "substation",
  solar = "solar-panel",
  storehouse = "aai-storehouse",
  accumulator = "accumulator",
  turret = "laser-turret",
  pipe = "se-space-pipe",
}
shared.fuel = "se-liquid-rocket-fuel"
-- The item the fuel is made from is found from this recipe, to charge for the fuel.
shared.fuel_recipe = "se-liquid-rocket-fuel"
-- Which parts each repair stage pays for, as the materials they are made of. Only the
-- two fuel pipes are free; the starting fuel is charged in the propulsion stage.
shared.stage_parts = {
  { "floor", "wall", "gate" },
  { "console" },
  { "engine", "tank" },
  { "storehouse" },
}
-- Parts a stage takes ready-made, as the items themselves.
shared.stage_items = {
  [4] = { "turret", "solar", "accumulator", "substation" },
}

-- The repaired ship: a hull 12 tiles wide and 21 long with a tapered nose, flying
-- nose-north as SE requires. Tile coordinates count from the top-left corner of the
-- hull's bounding box, (0, 0).
--
-- `front` gives, for each column from left to right, the row where the hull begins.
-- The 45-degree taper down to a 4-tile tip scores 100% on SE's streamlining formula
-- (spaceship-integrity.lua): no more than a third of the width may be flat, and each
-- side must step back over several rows.
--
--   rows 1-2    a laser turret (2 x 2) in the tip of the nose, against the asteroids
--               met on the way to orbit
--   rows 3-4    a substation (2 x 2) directly north of the console, to power it, with
--               an accumulator (2 x 2) on each side of it
--   rows 5-8    console (4 x 4)
--   rows 5-7    two solar panels (3 x 3), one each side of the console and level with
--               its front edge, filling the space out to the side walls. The console
--               needs only a trickle and the engines 100 kW each while flying; a panel
--               gives 60 kW at noon on the ground and about five times that in space
--               near the home planet.
--   rows 10-13  a storehouse (4 x 4, from AAI Containers) for cargo, with a clear row
--               between it and the console
--   row 11      a gate in each side wall
--   rows 14-16  two booster tanks (3 x 3) side by side, joined to each other, each
--               feeding straight into the engine below it; a space pipe on the outer
--               side of each tank is where fuel is piped in
--   rows 17-20  two rocket engines (3 x 4), their tails forming part of the rear hull
--   rows 18-19  a second substation between the engines, which need power as well: the
--               first one's supply area stops three rows short of them
-- An engine takes fuel through the top of its outer columns, and a tank gives it out
-- through the middle of each side, so each tank sits one column inboard of its engine.
shared.layout = {
  length = 21,
  front = { 4, 3, 2, 1, 0, 0, 0, 0, 1, 2, 3, 4 },
  -- Entity centres, measured from the top-left corner of the bounding box.
  consoles = { { x = 6, y = 7 } },
  substations = { { x = 6, y = 4 }, { x = 6, y = 19 } },
  solar_panels = { { x = 2.5, y = 6.5 }, { x = 9.5, y = 6.5 } },
  storehouses = { { x = 6, y = 12 } },
  turrets = { { x = 6, y = 2 } },
  accumulators = { { x = 4, y = 4 }, { x = 8, y = 4 } },
  tanks = { { x = 4.5, y = 15.5 }, { x = 7.5, y = 15.5 } },
  engines = { { x = 3.5, y = 19 }, { x = 8.5, y = 19 } },
  -- Tile coordinates of the gates and of the fuel pipes.
  gates = { { x = 0, y = 11 }, { x = 11, y = 11 } },
  pipes = { { x = 2, y = 15 }, { x = 9, y = 15 } },
}
shared.layout.width = #shared.layout.front

-- Sizes of the parts in tiles, for working out which tiles they cover.
shared.part_size = {
  console = { w = 4, h = 4 },
  tank = { w = 3, h = 3 },
  engine = { w = 3, h = 4 },
  substation = { w = 2, h = 2 },
  solar = { w = 3, h = 3 },
  storehouse = { w = 4, h = 4 },
  accumulator = { w = 2, h = 2 },
  turret = { w = 2, h = 2 },
}

function shared.in_hull(x, y)
  local l = shared.layout
  return x >= 0 and x < l.width and y < l.length and y >= l.front[x + 1]
end

-- The tiles a part covers, given its centre.
function shared.part_tiles(part, centre)
  local size, tiles = shared.part_size[part], {}
  local left, top = math.floor(centre.x - size.w / 2), math.floor(centre.y - size.h / 2)
  for y = top, top + size.h - 1 do
    for x = left, left + size.w - 1 do
      table.insert(tiles, { x = x, y = y })
    end
  end
  return tiles
end

-- Works out the hull: its floor tiles, where the walls go, and how many of each part
-- the ship contains. A hull tile needs a wall if any of the eight tiles around it is
-- outside the hull, because SE counts a diagonal gap as a leak.
function shared.build_layout()
  local l = shared.layout
  -- Hull-edge tiles that hold something other than a wall: gates and engine tails.
  local taken = {}
  for _, gate in ipairs(l.gates) do taken[gate.x .. "," .. gate.y] = true end
  for _, engine in ipairs(l.engines) do
    for _, tile in ipairs(shared.part_tiles("engine", engine)) do taken[tile.x .. "," .. tile.y] = true end
  end

  local tiles, walls = {}, {}
  for y = 0, l.length - 1 do
    for x = 0, l.width - 1 do
      if shared.in_hull(x, y) then
        table.insert(tiles, { x = x, y = y })
        local on_edge = false
        for dy = -1, 1 do
          for dx = -1, 1 do
            if not shared.in_hull(x + dx, y + dy) then on_edge = true end
          end
        end
        if on_edge and not taken[x .. "," .. y] then table.insert(walls, { x = x, y = y }) end
      end
    end
  end
  return {
    tiles = tiles,
    walls = walls,
    counts = {
      floor = #tiles, wall = #walls, gate = #l.gates,
      console = #l.consoles, engine = #l.engines, tank = #l.tanks,
      substation = #l.substations, solar = #l.solar_panels, storehouse = #l.storehouses, pipe = #l.pipes,
      accumulator = #l.accumulators, turret = #l.turrets,
    },
  }
end

-- Liquid rocket fuel for a round trip to orbit from a planet of the given radius: see
-- config.fuel_margin. `launch` is config.se_launch, and `fuel_value` the fuel's energy
-- in joules per unit. `cargo` gives the slots in one storehouse and the volume of one
-- booster tank.
function shared.round_trip_fuel(counts, radius, fuel_value, cargo, launch, margin)
  if not fuel_value or fuel_value <= 0 then return 0 end
  -- SE's structural stress for this hull: a point per tile, less three quarters of a
  -- point per wall and the allowance for empty floor, a tenth of the tiles.
  local structure = counts.floor * 0.9 - counts.wall * 0.75
  -- Its other measure is what the ship can carry: half a point per container slot and a
  -- point per 4,000 of booster tank. A launch is charged on the larger of the two.
  local carried = counts.storehouse * (cargo.slots or 0) * 0.5 + counts.tank * (cargo.tank_volume or 0) / 4000
  local stress = math.max(structure, carried)
  local energy = (launch.planet_delta_v + radius + launch.orbit_delta_v) * stress * launch.joules
  return math.ceil(energy * (1 + margin) / fuel_value / 1000) * 1000
end

return shared
