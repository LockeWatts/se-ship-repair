-- All tunable numbers live here.
local config = {}

-- Share of the normal build cost that the repair needs (0.5 = half price, as salvage).
-- The normal cost is whatever the spaceship part recipes cost when the game loads,
-- multiplied by the number of each part in the repaired ship.
config.salvage_factor = 0.5

-- Each repair stage is done in equal steps, like a rocket silo building rocket parts:
-- the wreck's recipe is one step, and the stage is finished after this many of them.
-- The hull goes in 1% steps. Systems and propulsion cost far less, so they use fewer,
-- larger steps to keep every amount a whole number. Outfitting is a single step.
config.stage_steps = { 100, 20, 20, 1 }

-- Stages whose parts are new, not salvaged from the wreck: they are charged in full,
-- without the salvage discount.
config.full_price_stages = { [4] = true }

-- Per-step amounts set by hand, by stage number, where the calculated one is awkward.
config.step_overrides = {
  [2] = { ["processing-unit"] = 10 },
}

-- The repaired ship starts with enough liquid rocket fuel for a round trip to orbit: a
-- launch from the planet it is on, a launch from orbit to come back, and this share on
-- top for the flying in between (0.1 = 10% extra). At the default planet size that is
-- about 86,000 of the tanks' 200,000.
--
-- The fuel is new, not salvage, so the last stage charges for it at full price, as the
-- item it is made from (rocket fuel) and at the default planet size: 85 a step.
config.fuel_margin = 0.1

-- Space Exploration's launch cost, from its spaceship.lua and zone.lua. A launch takes
-- `joules` of fuel per point of the ship's structural stress per unit of delta-v. A
-- planet's delta-v is `planet_delta_v` plus its radius, and a launch from orbit counts
-- as `orbit_delta_v`. `default_radius` is Nauvis at the default planet size, used if
-- Space Exploration will not say how big the planet is.
config.se_launch = { joules = 135000, planet_delta_v = 500, orbit_delta_v = 250, default_radius = 5692 }

-- Seconds one step takes once its materials are in.
config.step_time = 1

-- Ticks to wait after the mod starts before looking for the wreck, so the freeplay
-- scenario has created the crash site and its intro is under way (60 ticks = 1 second).
config.search_delay = 600

-- If the wreck no longer exists, a repair site is placed within this many tiles of spawn.
config.fallback_radius = 48

-- Ticks between repeated chat warnings while something is in the way.
config.warning_interval = 60 * 30

return config
