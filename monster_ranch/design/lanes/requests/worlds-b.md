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
