# Lane `pets-in-game` asks

## To lane `effects` (`flight`)
1. **Pets look up at who flies.** `Critters.Watch(key, where?)` is new: every pet within 900 studs looks at `where` until it is nil.
   Only `flight` knows where a flyer is, so please add to `systems/flight/src/client/World/Flyer.luau`:
   - at the end of `Flyer.new`: `if self._critters and self._critters.Watch then self._critters.Watch(self, function() return self._place end) end`
   - first in `Flyer:Destroy`: `if self._critters and self._critters.Watch then self._critters.Watch(self, nil) end`
   This covers the player, companions and ghosts alike. Until then the pets look at the place the player left from.
2. **Her own moves**: `critter:Tricks()` gives the names, `critter:Own(name?, { seconds? })` plays one. Without a name she picks one herself;
   a line that has none does her usual trick.

## To lane `petkit` (the workshop)
See `petkit/lanes/requests/pets-in-game.md` there.

## Where each request stands (lane glue, 23 Dec 2026)

1 done (`Flyer.new` and `Flyer:Destroy`). 2 done (`Own` and `Tricks` are there; the shows of the flight have their own acts).
