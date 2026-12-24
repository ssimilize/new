--[[
	Hops: from cushion to cushion up onto the hat of the duck (Config.JELLY), in numbers. A cushion throws whoever comes down on it to the
	next one, always in the same bow, whatever her size and speed are; the last one onto the hat, 75 up.

		local hops = Hops.new()
		hops:Step(dt, at, vx, vz) -> what, n, push      at = her feet; push = { up, x, z } for Mount:Fling
		     "throw" = cushion n has just thrown her    "flies" = and every moment after it    "hat" = she stands on it
		Hops.at(n) -> Vector3                           the top of cushion n, 4 = the hat
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = require(ReplicatedStorage.Systems.Story.Config).JELLY

local V = Vector3.new
local TOP = 6 -- of a cushion over the water
local LONG, HIGH = { 0.95, 1.1, 1.6 }, { 24, 36, 96 } -- seconds of each bow, and how high it goes
local PULL = 9 -- how hard she is held to it

local Hops = {}
Hops.__index = Hops

function Hops.at(n: number): Vector3
	local row = C.CUSHIONS[n]
	return if row then V(row.x, TOP, row.z) else V(C.HAT.x, C.HAT.up, C.HAT.z)
end

function Hops.new(): any
	return setmetatable({ n = nil :: number?, t = 0, rest = 0 }, Hops)
end

-- The bow of cushion n after the share k of its time. It is highest where it has to be, not in the middle.
local function bow(n: number, k: number): Vector3
	local a, b = Hops.at(n), Hops.at(n + 1)
	local rise = b.Y - a.Y
	-- y = a + p k - q k^2 with y(1) = b and its top at HIGH
	local top = HIGH[n] - a.Y
	local p = 2 * (top + math.sqrt(top * (top - rise)))
	local flat = a:Lerp(b, k)
	return V(flat.X, a.Y + p * k - (p - rise) * k * k, flat.Z)
end

function Hops:Step(dt: number, at: Vector3, vx: number, vz: number): (string?, number?, any)
	self.rest -= dt
	local new = false
	if not self.n and self.rest <= 0 and at.Y < TOP + 5 then
		for n, row in C.CUSHIONS do
			if (at.X - row.x) ^ 2 + (at.Z - row.z) ^ 2 < row.r * row.r then
				self.n, self.t, self.from, new = n, 0, at, true
				break
			end
		end
	end
	local n = self.n
	if not n then
		return nil
	end
	self.t += dt
	local long = LONG[n]
	if self.t >= long then
		if n == #C.CUSHIONS then
			self.n, self.rest = nil, 1.5
			return "hat", n
		end
		self.n, self.t, self.from, new = n + 1, 0, at, true
		n += 1
		long = LONG[n]
	end
	local k = self.t / long
	-- She comes down beside the middle of a cushion: in the first half of the bow she is brought back to it.
	local beside = (self.from - Hops.at(n)) * math.max(0, 1 - 2 * k)
	local want, next = bow(n, k) + V(beside.X, 0, beside.Z), bow(n, k + 0.02)
	local way = (next - bow(n, k)) / (0.02 * long)
	local push = {
		up = way.Y + (want.Y - at.Y) * PULL,
		x = way.X + (want.X - at.X) * PULL - vx,
		z = way.Z + (want.Z - at.Z) * PULL - vz,
	}
	return if new then "throw" else "flies", n, push
end

return Hops
