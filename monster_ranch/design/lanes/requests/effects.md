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

## sound (core/client/Stage/Sounds.luau)
The 36 shows and 12 finales use the sounds there are. Own sounds would make each line known with closed eyes:
`trick.<line>` for the 36 lines (one joke each: the anvil, the can opener, the burp of the black hole ...) and
`finale.<popcorn | strike | bath | disco | cheese | burp | boing | catch | storm | tornado | candy | sun>`. As soon as a
name exists the flight plays it (Tricks/Act asks `Stage.Sound:Names()` first).
