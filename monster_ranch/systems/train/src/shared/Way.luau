--!strict
--[[
	Way: where the rails lie. A closed ring in each open land (Rails.luau is made by tools/route.py); s = studs along it, any number, also negative.

		local way = Way.of("toon")            way.long, way.village = s of the place nearest to its village, way.door = s of the painted tunnel
		way:At(s) -> CFrame                   on the rails, in the world; it looks where the train goes (-Z), and up or down with the hill
		way:Near(x, z) -> s, aside            the place nearest to a point: aside = studs to the right of the rails (negative: left)
		way:Turn(s) -> n                      how it bends there, radians a stud
]]

local Content = game:GetService("ReplicatedStorage").Content
local Config = require(script.Parent.Config)
local Lands = require(Content.Lands)
local Rails = require(script.Parent.Rails) :: any

local Way = {}
Way.__index = Way

local made: { [string]: any } = {}

local function spline(a: number, b: number, c: number, d: number, t: number): number
	return b + 0.5 * t * (c - a + t * (2 * a - 5 * b + 4 * c - d + t * (3 * (b - c) + d - a)))
end

local function point(self: any, s: number): Vector3
	local u = (s % self.long) / self.gap
	local i, n = math.floor(u), #self.rows
	local t = u - i
	local a, b, c, d =
		self.rows[(i - 1) % n + 1],
		self.rows[i % n + 1],
		self.rows[(i + 1) % n + 1],
		self.rows[(i + 2) % n + 1]
	return Vector3.new(
		self.x + spline(a[1], b[1], c[1], d[1], t),
		spline(a[2], b[2], c[2], d[2], t),
		self.z + spline(a[3], b[3], c[3], d[3], t)
	)
end

function Way.of(land: string): any
	local way = made[land]
	if not way then
		local rows, row = Rails[land], Lands.ById[land]
		if not rows then
			return nil
		end
		local long = 0
		for i, a in rows do
			local b = rows[i % #rows + 1]
			long += math.sqrt((a[1] - b[1]) ^ 2 + (a[3] - b[3]) ^ 2)
		end
		way = setmetatable({ rows = rows, x = row.x, z = row.z, long = long, gap = long / #rows }, Way) :: any
		local village = Config.Villages[land]
		way.village = way:Near(row.x + village.x, row.z + village.z)
		way.door = (way.village - Config.BEFORE) % long
		made[land] = way
	end
	return way
end

function Way.At(self: any, s: number): CFrame
	local at = point(self, s)
	return CFrame.lookAt(at, point(self, s + 2))
end

function Way.Near(self: any, x: number, z: number): (number, number)
	local best, far = 0, math.huge
	for i, row in self.rows do
		local d = (self.x + row[1] - x) ^ 2 + (self.z + row[3] - z) ^ 2
		if d < far then
			best, far = (i - 1) * self.gap, d
		end
	end
	for _, step in { 5, 1.5, 0.4 } do
		local here = best
		for k = -3, 3 do
			local at = point(self, here + k * step)
			local d = (at.X - x) ^ 2 + (at.Z - z) ^ 2
			if d < far then
				best, far = here + k * step, d
			end
		end
	end
	local cf = Way.At(self, best)
	local right = cf.RightVector
	return best % self.long, (x - cf.X) * right.X + (z - cf.Z) * right.Z
end

function Way.Turn(self: any, s: number): number
	local a, b = Way.At(self, s - 6).LookVector, Way.At(self, s + 6).LookVector
	return math.asin(math.clamp(a.X * b.Z - a.Z * b.X, -1, 1)) / 12
end

-- From a to b along the way he goes, 0 .. long.
function Way.Ahead(self: any, a: number, b: number): number
	return (b - a) % self.long
end

return Way
