--!native
--[[
	Steps: what a hero leaves on the ground. It hears when a foot comes down, remembers the last few places and how old they
	are, and says how something lies or stands there. Nothing is left in the air, on the spot or while she sleeps.

		local steps = Steps.new(kit, { most = 7, life = 2.2, few = 5 })      so many places at once (few: for others), so many seconds each
		steps:Make(fn(slot) -> thing) -> things       in start: one for every place (it rests in between)
		steps:Step(dt)
		steps.fresh                the place that was trodden on in this very step, or nil
		steps.prints               newest first: { id, slot, side (1 left, -1 right), place, way, right, age, left, size }
		                           left = seconds until it is gone; size 1, less for the feet of a small quality or a far one
		steps:Each(things, fn(thing, print))      things[slot] belongs to a place; those without one are hidden
		steps:Rest(things)         hides those that belong to no place any more (for what is shown inside another's Each)
		steps:Flat(print, up?) -> cframe          it lies on the ground: v is her way, u is her right
		steps:Up(print, side?, up?, ahead?) -> cframe     it stands on the ground and looks at us
		Steps.life(print, came, went) -> 0..1.2   how large it is: pops up in `came` seconds, sinks in `went`
]]

local Ease = require(script.Parent.Ease)
local Toon = require(script.Parent.Toon)

type Any = any
local V = Vector3.new
local clamp, exp = math.clamp, math.exp

local Steps = {}
Steps.__index = Steps

local FEET = { { "leftankle", 1 }, { "rightankle", -1 } }

function Steps.new(kit: Any, row: Any?): Any
	local o: Any = row or {}
	local most = o.most or 7
	if not kit.own then
		most = math.min(most, o.few or 5)
	end
	return setmetatable({
		kit = kit,
		most = most,
		life = o.life or 2.2,
		apart = o.apart or 0.14,
		prints = {},
		time = 0,
		_id = 0,
		_last = -1,
		_feet = { { low = 0.5, up = false }, { low = 0.5, up = false } },
	}, Steps)
end

function Steps:Make(fn: (number) -> Any): { Any }
	local things = {}
	for i = 1, self.most do
		things[i] = fn(i)
		if i % 2 == 0 then
			Toon.rest()
		end
	end
	return things
end

function Steps:Step(dt: number)
	local kit = self.kit
	local hero = kit.hero
	self.time += dt
	self.fresh = nil
	local floor = hero.Floor
	local feet = hero:Feet().Position
	local before = self._feet_at or feet
	self._feet_at = feet
	if dt > 0 then
		local fast = (feet - before) / dt
		fast = V(fast.X, 0, fast.Z)
		if fast.Magnitude > 200 then
			fast = V(0, 0, 0)
			table.clear(self.prints)
		end
		self.fast = (self.fast or fast):Lerp(fast, 1 - exp(-dt * 12))
	end
	local speed = if self.fast then self.fast.Magnitude else 0
	local ground = floor and feet.Y - floor < 0.6

	for i, foot in FEET do
		local own = self._feet[i]
		local place = hero:At(foot[1]).Position
		local high = place.Y - (floor or feet.Y)
		if high > own.low + 0.22 then
			own.up = true
		end
		-- It learns how low this foot comes: every shoe is another one.
		own.low = if high < own.low then high else own.low + dt * 0.12
		if own.up and high < own.low + 0.08 then
			own.up = false
			if ground and speed > 2 and self.time - self._last >= self.apart then
				self._last = self.time
				self._id += 1
				local way = self.fast.Unit
				local print = {
					id = self._id,
					slot = (self._id - 1) % self.most + 1,
					side = foot[2],
					place = V(place.X, floor + 0.03, place.Z),
					way = way,
					right = way:Cross(V(0, 1, 0)),
					age = 0,
					left = self.life,
					size = 1,
				}
				table.insert(self.prints, 1, print)
				self.prints[self.most + 1] = nil
				self.fresh = print
			end
		end
	end
	for i = #self.prints, 1, -1 do
		local print = self.prints[i]
		if print ~= self.fresh then
			print.age += dt
		end
		print.left = self.life - print.age
		if print.left <= 0 then
			table.remove(self.prints, i)
		end
	end
end

function Steps:Each(things: { Any }, fn: (Any, Any) -> ())
	local used = {}
	for _, print in self.prints do
		local thing = things[print.slot]
		if thing and not used[print.slot] then
			used[print.slot] = true
			fn(thing, print)
		end
	end
	for i, thing in things do
		if not used[i] then
			thing:Hide()
		end
	end
end

function Steps:Rest(things: { Any })
	for i, thing in things do
		local there = false
		for _, print in self.prints do
			there = there or print.slot == i
		end
		if not there then
			thing:Hide()
		end
	end
end

function Steps:Flat(print: Any, up: number?): CFrame
	local y, z = print.way, V(0, -1, 0)
	return CFrame.fromMatrix(print.place + V(0, up or 0, 0), y:Cross(z), y, z)
end

function Steps:Up(print: Any, side: number?, up: number?, ahead: number?): CFrame
	return Toon.upright(
		self.kit,
		print.place + print.right * (side or 0) + print.way * (ahead or 0) + V(0, up or 0, 0)
	)
end

function Steps.life(print: Any, came: number, went: number): number
	return Ease.pop(print.age / came * 0.35, 1) * Ease.soft(clamp(print.left / went, 0, 1))
end

return Steps
