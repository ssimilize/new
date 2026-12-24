# Dew

In the morning everything one can do is wet with dew: drops lie in the grass around it and glitter by turns. Whoever does it for the first time that
day shakes them off, and that warms the egg on the back like four minutes of carrying (`design/wild/NUMBERS.md` 17.5; `nests` listens to
`Dew.Shaken { kind }`). It pays no stars. Nobody is told, nothing is counted, nothing is lost:
the drops are only there or not. A day begins at 05:00 UTC, as in `content/Calendar`; the drops wait all day, because somebody's evening is
somebody else's morning.

## How another system uses it

It depends on nothing, so anybody may name it in `OptionalDependencies`, on both sides.

    -- server, when the thing is done
    local Dew = ctx:GetSystem("Dew")
    if Dew then
        Dew:Take(player, "ring")        -- true the first time that day; nothing need be done with it
    end

    -- client, where the thing is put up; the same word
    local Dew = ctx:Get("Dew")
    self.dry = Dew and Dew:Drops(self.gate, "race")        -- and self.dry() before the thing is dropped

`thing` is an instance, a place (Vector3 on the ground) or a function that gives one of them. `wide` = half its width in studs, else it is measured.
Words in use: every kind of `systems/tasks` by its id; asked for: ring, hill, chain, bath, work, nest, leap, folk.
