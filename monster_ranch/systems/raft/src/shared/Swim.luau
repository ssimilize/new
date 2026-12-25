--!strict
--[[
	Swim: where Uncle Bob is, for the server and for every phone: his way (Course), and how high he lies: on the water, and when Medusa holds
	it in her lungs, on the sand.

	  local swim = Swim.new()                       swim:Set(rows, now?)     swim:State(t)     swim:Speed(t)
	  swim:Where(now) -> CFrame | nil               in the world; Mount:Frames wants exactly this
	  swim:In(now, x, z) -> x, z                    from the world into his own numbers
	  swim:Weighs(now, { { x, y, z, size } }) -> side, along, sum       who is on him and where it pulls: -1..1 each; and the row numbers aboard
	  Swim.dry(now) -> 0..1                         how much of the water is away
	  Swim.level(now) -> studs                      his middle over the sea of the world
]]

local Clock = require(game:GetService("ReplicatedStorage").Systems.Jelly.Clock)
local Tide = require(game:GetService("ReplicatedStorage").Systems.Land.Tide)
local Body = require(script.Parent.Body)
local Config = require(script.Parent.Config)
local Course = require(script.Parent.Course)

local Swim = {}
Swim.__index = Swim

local LIES = -14 -- the sand
local DRAUGHT = 1.4 -- so deep he sinks into it: his back is flat there

function Swim.dry(now: number): number
	return Clock.breath(now)
end

function Swim.level(now: number): number
	return math.max(Tide.ById.lagoon.low * Clock.breath(now), LIES - DRAUGHT)
end

function Swim.new(): any
	return setmetatable({
		track = Course.new(function(t)
			return math.clamp(Clock.breath(t) * 2.5, 0, 1)
		end),
	}, Swim)
end

function Swim.Set(self: any, rows: { any }, now: number?)
	self.track:Set(rows, now)
end

function Swim.State(self: any, t: number): any
	return self.track:State(t)
end

function Swim.Speed(self: any, t: number): (number, number)
	return self.track:Speed(t)
end

function Swim.Where(self: any, now: number): CFrame?
	local x, z, r = self.track:At(now)
	if not x then
		return nil
	end
	return CFrame.new(Config.X + x, Swim.level(now), Config.Z + z) * CFrame.Angles(0, r, 0)
end

function Swim.In(self: any, now: number, x: number, z: number): (number, number)
	local ax, az, r = self.track:At(now)
	local dx, dz = x - Config.X - ax, z - Config.Z - az
	local c, s = math.cos(-r), math.sin(-r)
	return dx * c + dz * s, dz * c - dx * s
end

function Swim.Weighs(self: any, now: number, bodies: { any }): (number, number, number, { number })
	local side, along, sum, aboard = 0, 0, 0, {}
	local level = Swim.level(now)
	for n, body in bodies do
		local x, z = self:In(now, body.x, body.z)
		local y = Body.top(x, z)
		-- whoever jumps about on him is still aboard; whoever flies over him is not
		if y and body.y - level > y - 9 and body.y - level < y + 14 + body.size * 8 then
			local w = Config.WEIGHS[body.size + 1]
			side += w * math.clamp(x / Body.WIDE * 1.5, -1, 1)
			along += w * math.clamp(z / Body.LONG * 1.5, -1, 1)
			sum += w
			table.insert(aboard, n)
		end
	end
	local all = sum + Config.HIMSELF
	return side / all, along / all, sum, aboard
end

return Swim
