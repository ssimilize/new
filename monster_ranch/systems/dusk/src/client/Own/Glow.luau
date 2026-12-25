--[[
	Glow, client: under the dark lamp lie two prints, that of a house, and in it that of a kitten; by turns they glow, and with each turn a light goes
	up into the lamp: be this, then that. Whoever really does it sends up as many as she lets go. When it is full the lamp jumps on.
]]

local Own = game:GetService("ReplicatedStorage").Systems.Dusk.Own
local Mark = require(script.Parent.Parent.Mark)
local Rule = require(Own.Glow)

local Glow = {}
Glow.__index = Glow

local C, V = CFrame.new, Vector3.new
local AWAY = C(0, -4000, 0)
local SPARKS = 10
local FLIES = 1.1
local LAMP = V(0, 118, 44) -- where his lamp hangs, before him: Figures/Angler with its scale

function Glow.Names(): { string }
	return { "angler/spark", table.unpack(Mark.Names()) }
end

function Glow.new(ctx: any, ground: any): any
	local self = setmetatable({ ctx = ctx, ground = ground, sparks = {}, turn = 0, n = 0 }, Glow)
	for i = 1, SPARKS do
		self.sparks[i] = { thing = ctx.World.Kit:Put("angler/spark", AWAY), at = -9 }
	end
	self.large, self.small = Mark.new(ctx, 2), Mark.new(ctx, 0, 2.4)
	return self
end

function Glow:_fly(from: Vector3, now: number, i: number)
	self.n = self.n % SPARKS + 1
	local one = self.sparks[self.n]
	one.from, one.at, one.side = from, now + i * 0.09, (i % 3 - 1) * 14
end

function Glow:Step(dt: number, now: number, see: any, up: number)
	local on = see.wish == "glow" and up > 0
	self.now = now
	local x, z = Rule.spot(see)
	local y = self.ground(x, z)
	local lamp = V(see.x - see.fx * LAMP.Z, self.ground(see.x, see.z) + LAMP.Y, see.z - see.fz * LAMP.Z)
	local turn = math.floor(now / 1.1)
	if on and see.mood == "wish" and turn ~= self.turn and turn % 2 == 1 then
		self:_fly(V(x, y + 6, z), now, 0) -- so it goes
	end
	self.turn = turn
	local at = C(x, y + 0.2, z) * CFrame.Angles(0, math.atan2(see.fx, see.fz), 0)
	self.large:Place(if on then at else nil, dt, turn % 2 == 0)
	self.small:Place(if on then at * C(0, 0.35, -2.4) else nil, dt, turn % 2 == 1)
	for i, one in self.sparks do
		local t = (now - one.at) / FLIES
		if t >= 0 and t < 1 and on then
			local p = one.from:Lerp(lamp, t * t * (3 - 2 * t))
			local out = math.sin(t * math.pi)
			p += V(-see.fz * one.side * out, 16 * out, see.fx * one.side * out)
			one.thing:PivotTo(C(p) * CFrame.Angles(now * 3, now * 5 + i, 0))
		else
			one.thing:PivotTo(AWAY)
			if t >= 1 and one.from then
				one.from, one.at = nil, -9
				self.ctx.Stage.Fx:Burst("sparkle", lamp, { size = 3 })
			end
		end
	end
end

function Glow:Pose(how: any, see: any)
	if see.wish == "glow" and see.mood == "wish" then
		how.dark = true
	end
end

function Glow:Fact(fact: any)
	if fact.what == "lit" then
		local now = self.now or 0
		local from = V(fact.x, self.ground(fact.x, fact.z) + 8, fact.z)
		for i = 1, fact.n do
			self:_fly(from, now, i)
		end
		self.ctx.Stage.Sound:Play("sparkle", { at = from, pitch = 0.9 + 0.05 * fact.n })
	end
end

function Glow:Destroy()
	for _, one in self.sparks do
		self.ctx.World.Kit:Drop(one.thing)
	end
	self.large:Destroy()
	self.small:Destroy()
end

return Glow
