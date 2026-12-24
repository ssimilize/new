# Requests of lane effects

Everything here is ready to call; a line each is missing in files of others.

## pets-in-game (core/client/Critters/init.luau, `World:Cue`, name "evolve")
`options` for `stage.Moment("evolve", middle, options)` wants `craft = critter.row.world`: then a jelly pet bursts out of
jelly and a plush one out of stuffing and buttons, wherever she stands. Without it she gets the world the player is in.

## The lead (systems/seesaw/src/client/Show.luau, `Show:_bang`)
`Stage.Moment("bang", place, { size = ..., ground = ... })` -> add `kg = <all who jump, together>` and leave out `size`:
20 kg drops like a sock, 200 kg, 2 t, 20 t, and from 50 t on the picture shakes, the ground cracks, a pillar stands.
And for a launch of many: `Stage.Moment("together", middle of the square)` once, instead of one bang for each.

## eggs
`Stage.Moment("hatch", egg, { rarity = "common" | "uncommon" | "rare" | "legendary", colour = ... })` is there if you
want four rungs from one call; your own show may keep what it has.

## Everything small hops when a giant lands: `Stage.Ground` (props, pets-in-game, ranch, seesaw)
`Stage.Moment("land.giant")` and bangs from 8 t on shake the whole ranch like a snow globe. Whoever owns small things registers them:
- props (`systems/decor/src/client/World/Troupe.luau`): one line for each piece, `piece.hop = Stage.Ground:Add(...)`; a model that
  stands still as it is, a piece whose parts are moved every frame with a function(rise, tilt). Call what it returns when the piece goes.
- pets-in-game (`Critters/init.luau`, `_cue` "step"): for `h > 14` also `stage.Ground:Print(critter.place, h * 0.2, { craft = <world of the
  ground> })`: a footprint that heals, each craft in its own way. And `Stage.Ground:Add(function(rise, tilt))` for pets under 6 studs, or
  leave them to `Thump`, which squashes them already.
- ranch: jars, signs, the clock and so on, `Stage.Ground:Add(model)`.

## props: trails to sell
`content/Trails.luau` has eighteen, two a world, with a proposal for hearts. On the server
`ctx:GetSystem("Flight"):RegisterTrail("Wardrobe", function(player) return <id worn> or nil end)` and everybody sees it.
Pictures for the shop: `python tools/shot.py flight/flight_trails`.

## sound (core/client/Stage/Sounds.luau)
The 36 shows and 12 finales use the sounds there are. Own sounds would make each line known with closed eyes:
`trick.<line>` for the 36 lines (one joke each: the anvil, the can opener, the burp of the black hole ...) and
`finale.<popcorn | strike | bath | disco | cheese | burp | boing | catch | storm | tornado | candy | sun>`. As soon as a
name exists the flight plays it (Tricks/Act asks `Stage.Sound:Names()` first).

## Where each request stands (lane glue, 23 Dec 2026)

- evolve with `craft`: done (`Critters/init.luau`).
- bang with `kg`: done (`Show:_bang`). `together` for a launch of many: done, once for all from three riders on (`together/Gather.luau`); whoever looks on gets cheer, bang and a jolt.
- hatch with four rungs: not worth it: the hatch of lane eggs has its own show for every rarity.
- everything small hops: done for decor, toys and ranch (`hop = true`); done for Toon Meadows and the plaza too (`place:Put(..., { hop = true })`). Footprint of a giant: done on the ranch (`Small:Print`), done on the plaza (`Gather.luau`). Pets under 6 studs: done by `Thump`.
- trails to sell: done (`Toys` registers the trail that is worn).
- own sounds for 36 tricks and 12 finales: done (lane sound, 24 Dec 2026): `core/client/Stage/Jokes.luau`; a new line needs its row `trick.<line>` there, `StageMusic` says so.
