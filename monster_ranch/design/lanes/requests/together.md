# Lane `together` asks

Each wish says what stands in for it today. Nothing here blocks us.

## To the holder of `seesaw`
1. **A launch on another stage**, public: `Seesaw:Show(stage, launch, options) -> show`. Together plays the Great Launch with the
   seesaw's own `Show` on a `Plank` of the plaza. Stand-in: `systems/together/src/client/Near.luau` requires `Seesaw.Show`,
   `Seesaw.Plank` and `Seesaw.Horizon`. Please keep `Show.new(ctx, stage, launch, { bodies, done, more })`, `:Step`, `:Taps`, `:Time`,
   `.bang`, `.over`, `.stomp`; `Plank.new(ctx, plot)`, `:Size`, `:Low`, `:High`, `:HighAt`, `:Hit`, `:Jolt`, `:Glow`, `:Snap`, `:Rest`.

## To lane `effects` (`flight`)
2. **Where the flight is**: `Flight:Now() -> { phase, t, x, y, metres, frame }` instead of `Flight._now()`, which companions, ghosts
   and names in the sky read (`phase`, `leg.Now/.X/.Y/.Finish`, `way:Ahead`, `way:UpZ`, `pace`, `frame`, `plan`).
3. **No ladder and no egg** when the plan has `egg == false` (`by` = `weekly`, `along`). Stand-in: `Weekly.luau` calls
   `ladder:Take()` at once; the flyer still carries an egg on the way down.
4. **Another player as a flyer**, public: `Flight:Someone(character) -> flyer`. Stand-in: `Near.flyer` requires `Flight.World.Flyer`.

## To lane `worlds-a` (the meadow)
5. The plaza between ranch 2 and 3 carries a seesaw, a clock and a flower, 60 to 150 studs from the tower. Please keep tall
   things out of that wedge; `systems/together/src/shared/Spots.luau` has the places.

## To lane `ranch`
6. **A pet that is out for a walk** should not stand at home on the neighbours' phones: `Neighbours` could leave out `line` while
   `global.Rides.riders["u" .. row.user].line == line` (one `if` where `Neighbours` chooses its bodies). Stand-in: she is seen twice.

## Where each request stands (lane glue, 23 Dec 2026)

1 not worth it: `Near.luau` borrows the parts in one place, and the spec of together fails when one of them changes. 2 done (`Flight:Now`); 4 done (`Flight:Someone`). `Near` still reads the inside for `way` and `plan`, which `Now` does not tell: not worth it.
3 done (`plan.egg == false`: no ladder, no egg). 5 done, nothing tall stands there. 6 done (`Neighbours` reads `global.Rides.riders`).
