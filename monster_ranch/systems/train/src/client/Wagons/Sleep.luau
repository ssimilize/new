--[[
	Sleep: guards in hammocks, a bubble at each nose. Loose boards bear a kitten, ducks a horse. On a wrong foot the nearest guard reaches out
	in his sleep, hugs whoever it was for his pillow, and puts it down at the beginning of the piece.
]]
local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles

local Sleep = { Names = { "train/creak", "train/ducks", "train/guard", "train/bubble" } }
Sleep.__index = Sleep

function Sleep.new(inside: any, n: number, state: any): any
	local self =
		setmetatable({ inside = inside, n = n, time = 0, strips = {}, guards = {}, hug = nil }, Sleep) :: any
	local at = inside:At(n)
	for i, strip in state.strips do
		local thing =
			inside:Thing(if strip.size == 0 then "train/creak" else "train/ducks", { shadow = false })
		self.strips[i] =
			{ it = thing, at = at * CF(0, 0, (strip.from + strip.to) / 2), size = strip.size, wobble = 0 }
	end
	for i = 1, 4 do
		local side = if i % 2 == 1 then -1 else 1
		self.guards[i] = {
			it = inside:Thing("train/guard"),
			bubble = inside:Thing("train/bubble", { shadow = false }),
			at = at * CF(side * 8, 5.2, 6 + i * 7.4) * TURN(0, if side < 0 then 0 else math.pi, 0),
			side = side,
			i = i,
		}
	end
	return self
end

function Sleep:Step(dt: number, state: any, _now: number, here: boolean)
	self.time += dt
	local time, inside = self.time, self.inside
	local x, z, size = inside:Me(self.n)
	local on = nil
	for i, strip in self.strips do
		local row = state.strips[i]
		local under = here and z > row.from - 0.4 and z < row.to + 0.4
		if under then
			on = strip
		end
		strip.wobble = math.max(0, strip.wobble - dt * 1.6)
		local w = strip.wobble
		strip.it:At(
			strip.at * CF(0, 0.12 * math.sin(time * 40) * w, 0) * TURN(0, 0, 0.012 * math.sin(time * 33) * w),
			1,
			V(1, 1 + 0.25 * math.sin(time * 26) * w, 1)
		)
	end
	-- Whoever walks here on the right size makes hardly a sound; one hears that it is hardly.
	if on and math.floor(z / 2.2) ~= self.stepped then
		self.stepped = math.floor(z / 2.2)
		local spot = inside:At(self.n) * V(x, 0, z)
		if on.size == 0 then
			inside:Say("creak", spot, 1.9, if size == 0 then 0.18 else 0.7)
		else
			inside:Say("squeak", spot, 1.6, if size == 1 then 0.12 else 0.7)
		end
		on.wobble = math.max(on.wobble, if on.size == size then 0.12 else 1)
	end
	for _, guard in self.guards do
		local breath = math.sin(time * 1.5 + guard.i * 1.3)
		local cf = guard.at * TURN(0.05 * math.sin(time * 1.1 + guard.i), 0, 0.04 * breath)
		if self.hug and self.hug.guard == guard then
			local t = (time - self.hug.at) / 0.9
			if t >= 1 then
				self.hug = nil
			else
				local me = inside:At(self.n) * V(x, 2 + size * 3, z)
				local k = math.sin(t * math.pi) ^ 0.6
				cf = CF(cf.Position:Lerp(me, k * 0.86)) * cf.Rotation
			end
		end
		guard.it:At(cf, 1, V(1 + 0.03 * breath, 1 + 0.05 * breath, 1))
		local blow = math.max(0.12, 0.9 + 0.8 * breath)
		guard.bubble:At(cf * CF(3.4 + blow / 2, 2.3, 2.7), blow)
		if breath > 0.985 and time - (guard.snored or -9) > 3 then
			guard.snored = time
			inside:Say("snore", cf.Position, 0.9 + guard.i * 0.12, 0.6)
			inside.ctx.Stage.Fx:Burst("zzz", (cf * CF(2, 5, 3)).Position, { size = 1.2 })
		end
	end
	-- She stands before a piece in the wrong size: the silhouette that would do glows.
	local past = state.past["u" .. game:GetService("Players").LocalPlayer.UserId] or 0
	local nextOne = state.strips[past + 1]
	if here then
		inside:Wants(
			if not state.open
					and nextOne
					and nextOne.size ~= size
					and z > nextOne.from - 9
				then nextOne.size
				else nil
		)
	end
end

function Sleep:Fact(fact: any, mine: boolean)
	local inside = self.inside
	if fact.what == "slip" then
		local strip = self.strips[fact.strip]
		if strip then
			strip.wobble = 1
		end
		local best, far = nil, math.huge
		for _, guard in self.guards do
			local d = math.abs((guard.at.Position - strip.at.Position).Z)
			if d < far then
				best, far = guard, d
			end
		end
		inside:Say(if strip.size == 0 then "creak" else "squeak", strip.at.Position, 0.8, 1.2)
		inside.ctx.Stage.Sound:Voice("budling", "giggle", { at = best.at.Position, volume = 0.9 })
		inside.ctx.Stage.Fx:Burst("hearts", best.at.Position, { size = 1.8 })
		if mine then
			self.hug = { guard = best, at = self.time }
			inside:Slip(self.n, fact.back)
		end
	elseif fact.what == "past" then
		inside:Say("star", self.strips[fact.strip].at.Position, 1 + fact.strip * 0.12, 0.8)
	end
end

function Sleep:Destroy()
	for _, strip in self.strips do
		strip.it:Destroy()
	end
	for _, guard in self.guards do
		guard.it:Destroy()
		guard.bubble:Destroy()
	end
	self.inside:Wants(nil)
end

return Sleep
