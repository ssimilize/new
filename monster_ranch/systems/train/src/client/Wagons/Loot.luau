--[[
	Loot: what he has carried off. What is as large as I am hops when I come near, sits on my back when I walk through it, and jumps into the box
	with my picture on it.
]]
local Players = game:GetService("Players")

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles

local Loot = {
	Names = {
		"train/small_1",
		"train/small_2",
		"train/small_3",
		"train/large_1",
		"train/large_2",
		"train/large_3",
		"train/drawer",
		"train/trunk",
	},
}
Loot.__index = Loot

function Loot.new(inside: any, n: number, state: any): any
	local self = setmetatable({ inside = inside, n = n, time = 0, things = {}, boxes = {} }, Loot) :: any
	local at = inside:At(n)
	for i, thing in state.things do
		self.things[i] = {
			it = inside:Thing(`train/{if thing.size == 0 then "small" else "large"}_{thing.look}`),
			at = at * CF(thing.x, 0, thing.z) * TURN(0, math.pi + i * 0.7, 0),
			flight = 1,
		}
	end
	for i, box in state.boxes do
		self.boxes[i] = {
			it = inside:Thing(if box.size == 0 then "train/drawer" else "train/trunk"),
			at = at * CF(box.x, 0, box.z),
			size = box.size,
			bounce = 0,
		}
	end
	return self
end

function Loot:_carrier(who: string): Vector3?
	local Mount = self.inside.ctx:Get("Mount")
	local user = tonumber(string.sub(who, 2)) or 0
	if user == Players.LocalPlayer.UserId then
		local at = Mount:Place()
		return at and at.Position
	end
	local seen = Mount:Seen(user)
	return seen and seen.at
end

function Loot:Step(dt: number, state: any, _now: number, here: boolean)
	self.time += dt
	local inside, time, at = self.inside, self.time, self.inside:At(self.n)
	local x, z, size = inside:Me(self.n)
	local stowed = { [0] = 0, [1] = 0 }
	local carries, wants = nil, nil
	for i, one in self.things do
		local row = state.things[i]
		local to, scale = nil, 1
		if row.home then
			local n = stowed[row.size]
			stowed[row.size] += 1
			local box = self.boxes[row.size + 1]
			to = box.at
				* CF((n - 1) * (if row.size == 0 then 1.4 else 2.7), if row.size == 0 then 0.6 else 1.4, 0)
				* TURN(0, math.pi + (n - 1) * 0.3, (n - 1) * -0.14)
			scale = if row.size == 0 then 0.86 else 0.62
		elseif row.by then
			local feet = self:_carrier(row.by)
			local tall = if row.size == 0 then 2.1 else 8.4
			if feet then
				to = CF(feet + V(0, tall + 0.25 * math.abs(math.sin(time * 11)), 0))
					* TURN(0.1 * math.sin(time * 9), time * 0.7, 0.12 * math.sin(time * 7))
			end
			if row.by == "u" .. Players.LocalPlayer.UserId then
				carries = row
			end
			scale = if row.size == 0 then 0.8 else 0.75
		end
		if not to then
			local spot = at * CF(row.x, 0, row.z) * TURN(0, math.pi + i * 0.7, 0)
			local near = here and (row.x - x) ^ 2 + (row.z - z) ^ 2 < 14 ^ 2
			local hop = if near
					and row.size == size
					and not carries
				then math.abs(math.sin(time * 6 + i)) * 0.9
				else 0
			to = spot * CF(0, hop, 0) * TURN(0, 0, 0.03 * math.sin(time * 3 + i))
		end
		if one.home ~= row.home or one.by ~= row.by then
			one.home, one.by = row.home, row.by
			one.from, one.flight = one.shown or to, 0
		end
		one.flight = math.min(1, one.flight + dt * 3.2)
		local u = one.flight
		if u < 1 and one.from then
			to = one.from:Lerp(to, u) + V(0, 5 * 4 * u * (1 - u), 0)
		end
		one.shown = to
		one.it:At(to, scale)
		if not wants and not row.home and not row.by then
			wants = row
		end
		if not row.home and not row.by and row.size == size then
			self.same = true
		end
	end
	for _, box in self.boxes do
		box.bounce = math.max(0, box.bounce - dt * 1.8)
		local calls = carries and carries.size == box.size
		local b = box.bounce * math.sin(time * 24) * 0.25 + (if calls then 0.06 * math.sin(time * 8) else 0)
		box.it:At(
			box.at * CF(0, if calls then math.abs(math.sin(time * 5)) * 0.5 else 0, 0),
			1,
			V(1 - b, 1 + b, 1 - b)
		)
	end
	if here then
		-- Nothing of my size is left: be the other one.
		inside:Wants(if not state.open and not carries and wants and not self.same then wants.size else nil)
	end
	self.same = false
end

function Loot:Fact(fact: any, mine: boolean)
	local inside = self.inside
	local one = self.things[fact.n or 0]
	local at = one and one.shown and one.shown.Position
	if fact.what == "take" then
		inside:Say("pop", at, 1.3)
		if mine then
			inside.ctx.Stage.Buzz("light")
		end
	elseif fact.what == "drop" then
		inside:Say("bounce", at, 0.9)
	elseif fact.what == "home" and one then
		inside:Say("thud", at, 1.4)
		inside:Say("star", at, 1.2)
		for _, box in self.boxes do
			if at and (box.at.Position - at).Magnitude < 14 then
				box.bounce = 1
			end
		end
		inside.ctx.Stage.Fx:Burst("stars", at, { size = 1.8 })
	end
end

function Loot:Destroy()
	for _, one in self.things do
		one.it:Destroy()
	end
	for _, box in self.boxes do
		box.it:Destroy()
	end
	self.inside:Wants(nil)
end

return Loot
