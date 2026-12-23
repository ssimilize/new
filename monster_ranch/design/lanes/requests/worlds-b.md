# Requests of lane worlds-b (Clay Canyon, Plush Hills)

## 1. What a hit does to the hand: `grip` (systems/flight, about 35 lines)

Why: lump and yarn have `shove = 0`, so today a hit in these two worlds costs the chain and is otherwise not felt. The pictures exist
(`WorldClay` puts the lump on the glass, `WorldPlush` the thread, both on `Flight.Hit`); this is the other half.
The bible says for yarn: "touched, steering is half as quick for 1 second" (content, set_worlds); this is that, with a thread one can snap earlier.
For lumps it says only that they fall onto a shadow; that they stick is my proposal for what a touch does.
Both only make the body slower than the hand, never faster, so `Judge` needs no change and always believes the way.

`systems/flight/src/shared/Config.luau`: `HAZARDS.lump.grip = "clay"`, `HAZARDS.yarn.grip = "thread"`, `GRIP = { clay = 2, thread = 1 }` (seconds).

`systems/flight/src/client/Leg.luau`:

```lua
-- in Leg.new:            Grip = nil :: any,      Freed = nil :: string?,
-- in Leg:_pass, at the end of `if what == "hit" then`:
		local grip = Config.HAZARDS[item.hazard].grip
		if grip then
			self.Grip = { kind = grip, hazard = item.hazard, x = x, y = y, till = item.t + Config.GRIP[grip] }
		end
	elseif what == "ring" and self.Grip and self.Grip.kind == "clay" then
		self.Grip.till -= 0.7 -- every ring knocks a piece off

-- What holds a flyer after a hit. Never faster than the hand alone.
function Leg:_held(handX: number, handY: number): (number, number)
	local grip = self.Grip
	if not grip then
		return handX, handY
	end
	local dx, dy = self:_wrap(handX - grip.x), handY - grip.y
	if self.Now >= grip.till or (grip.kind == "thread" and dx * dx + dy * dy > 64) then
		self.Grip, self.Freed = nil, grip.hazard -- the thread snaps when the hand is 8 studs away
		return handX, handY
	end
	if grip.kind == "clay" then -- heavy: the hand is followed with half the will
		return self.X + self:_wrap(handX - self.X) * 0.55, self.Y + (handY - self.Y) * 0.55
	end
	return self:_wrap(grip.x + dx * 0.5), grip.y + dy * 0.5 -- tied to the spot
end

-- in Leg:Step, before self:_body(dt, handX, handY):
	self.Freed = nil
	handX, handY = self:_held(handX, handY)
```

`systems/flight/src/client/init.luau`, after the events of a step: `if flight.leg.Freed then cue("Free", { hazard = flight.leg.Freed }) end`.
(`what == "ring"`: use the word Tally gives for a caught ring.) With `Flight.Free` I let the thread and the lump jump off the glass in that moment.

Meanwhile: thread and lump stay for a fixed two seconds.

## 2. Hazards that move as the bible says (question, nothing is blocked)

The bible: "Clay lumps fall onto a shadow shown 1 second before", "Yarn sweeps across". `systems/flight` puts both where they are and lets them
be. If the course can say how an item comes (`item.from`, one second before `t`), the recipes `clay/lump`, `clay/print` (the shadow) and
`plush/yarn` are ready for it; the place where it counts would stay the same, so `Judge` would not change.

## 3. The same wall stands in the other worlds (for the lead and the other world lanes)

The red wall at 314 m was no island: it was the closed throat of the mouth in the wheel, 100 % of the picture for 1.3 s. When a world is new, the
picture stands still for a second (`HOLD`, systems/worlds) exactly in its floor. Clay and Plush are open there now.
Measured with `systems/world_clay/tests/sight.spec.luau` on 23 Dec 2026 (first way of moments, three heights, up and down; nothing found on any dive).
It counts triangles and knows nothing of glass, so what is see-through (perhaps `film/beam`, `painted/lake`) has to be looked at:

| World | Fills the picture | How much | How long | From z |
|---|---|---|---|---|
| jelly | `jelly/ceil` | 100 % | 1.3 s | 0.93 |
| foil | `foil/lost` | 100 % | 0.7 to 0.8 s | 3.90 |
| painted | `painted/canvas`; `painted/lake` | 100 %; 100 % | 0.3 to 0.8 s; 0.3 to 0.5 s | 4.95; 5.75 |
| film | `film/reel`; `film/beam` | 100 %; 90 to 94 % | 1.0 to 1.2 s; 0.7 to 0.9 s | 5.95; 6.60 |
| fluff | `fluff/floor_pillow`; `fluff/cat_awake` | 100 % | 1.1 to 1.4 s | 6.94 |
| moon (in work) | `moon/tile`; `moon/scope` | 100 %; 70 % | 0.9 to 1.4 s; 0.9 to 1.5 s | 7.92; 8.69 |

To use it: copy the spec, change the line `PACK, PLACE, FOLDER`; the pack needs `Moments.Force`, or drop that line. One cure for all would be to
hold the breath about 0.4 s before the floor instead of in it (systems/worlds): not tried.

Done by effects (23 Dec): 1 (clay lags at most 1.2 studs; cue `Flight.Free { hazard }`) and 2 (lumps fall onto `clay/print`, yarn rolls across).

## Where each request stands (lane glue, 23 Dec 2026)

1 done. 2 done. 3 jelly is open now (`world_jelly/tests/sight.spec.luau`); foil, painted, film, fluff and moon: done. One spec for all: `systems/worlds/tests/Sight.luau`.
