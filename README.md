# Space Exploration: Ship Repair

Your first spaceship is the one you crashed in.

In [Space Exploration](https://mods.factorio.com/mod/space-exploration), this mod turns the wreck at the crash site into a repair project. Finish it and the wreck is rebuilt, where it lies, as a working spaceship. It also adds crude recipes that make spaceships buildable from rocket science.

## How it works

The crashed ship becomes a repair site, and each stage is done a little at a time, the way a rocket silo builds a rocket. Open the wreck to see what one step needs and, in the panel beside it, how far the stage has come. Keep it supplied and it keeps going.

1. **Hull** (100 steps): the floor, walls and doors.
2. **Systems** (20 steps): the spaceship console.
3. **Propulsion** (20 steps): the rocket engines and booster tanks, and the fuel for a first trip. This stage needs the new Spaceship repair technology.
4. **Outfitting** (1 step): the ship's power, storage and defence. It takes 2 substations, 2 solar panels, 2 accumulators and a laser turret ready-made, plus the steel and concrete for a storehouse.

When the last stage finishes, the wreck is replaced by a complete spaceship about its own size. It is an ordinary Space Exploration ship from then on. It powers itself: two solar panels beside the console and two accumulators feed two substations, one by the console and one between the engines. A laser turret in the nose deals with the asteroids met on the way to orbit. A storehouse amidships gives it 256 slots of cargo space, about half a cargo rocket. Its booster tanks hold enough liquid rocket fuel to launch, reach orbit and come back down once, and a space pipe beside each tank is where you pipe in more.

In total each of the first three stages costs about half of what the same parts cost to craft with the crude recipes, which is close to what Space Exploration's own recipes would charge. Whatever is new, not salvage, is charged in full: the fuel the ship starts with (85 rocket fuel per propulsion step) and everything in the outfitting stage.

## Spaceships at rocket science

Space Exploration's own spaceship recipes, and the technologies that unlock them, are left as they are. Alongside them this mod adds a crude way to build:

- **Crude recipes** for every spaceship part ("Crude spaceship floor" and so on). They make the same parts from the materials rockets are built of, at about twice the raw material cost of the proper recipes.
- **Crude technologies** that unlock them: a crude Spaceship technology in the cargo rocket launch pad's place, and crude clamp and ion engine technologies after it.

Spaceship repair sits beside the launch pad at rocket science, and the crude Spaceship technology follows it. You repair your first ship, learn to build crude ones, and reach Space Exploration's proper recipes when you get to them.

Two of Space Exploration's own prototypes do change. The first two spaceship integrity levels move earlier, so an early ship can grow a little, and space pipes can be crafted on the ground.

## Good to know

- The wreck can no longer be mined or destroyed.
- The finished ship needs a 12 x 21 tile area centred on the wreck. It is outlined from the start of the propulsion stage until the ship is built. Trees, rocks and loose wreckage are cleared automatically; anything you built there has to be moved first, and the mod tells you what is in the way.
- Added to an existing save where the wreck is gone, the mod places a repair site near spawn.
- Repair costs and timings are set in `config.lua`, the ship's layout in `shared.lua`, and the crude part recipes in `crude-recipes.lua`.
- The ship has a tapered nose and scores 100% on Space Exploration's streamlining.

## Requirements

- Factorio 2.1
- Space Exploration 0.7.64 or later
- AAI Containers & Warehouses 0.4.0 or later, for the ship's storehouse

It replaces Space Exploration: Early Spaceships and cannot be used alongside it.

## Credits

Space Exploration is by Earendel. Where the crude technologies sit follows the design of Early Spaceships by stringweasel; see `NOTICE.md`. This mod contains none of Space Exploration's code or artwork.

Released under the MIT licence; see `LICENSE`.
