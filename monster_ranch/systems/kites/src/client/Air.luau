--!strict
--[[
	Air: from the numbers of the flight to a place in the world, for everything on one hill the same way. High up a kite keeps its height over the
	place where she stands; what comes down comes down to the ground there, however far the hill has fallen away.

	  local air = Air.new(Land, hill)
	  air:Feet(n, side, ahead?) -> CFrame     on the ground at peg n, looking where the wind blows
	  air:At(n, x, y, out) -> Vector3, ground
	  air:Spot(side, ahead) -> Vector3        on the ground, from the middle of the row
	  air.way, air.right                      unit vectors
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Kites
local Spot = require(Shared.Spot)

local Air = {}
Air.__index = Air

function Air.new(Land: any, hill: any): any
	local rx, rz = Spot.right(hill)
	return setmetatable({
		Land = Land,
		hill = hill,
		way = Vector3.new(hill.way[1], 0, hill.way[2]),
		right = Vector3.new(rx, 0, rz),
		tops = {},
	}, Air)
end

function Air:Spot(side: number, ahead: number): Vector3
	local x, z = Spot.at(self.hill, side, ahead)
	return Vector3.new(x, self.Land:Floor(x, z), z)
end

function Air:Feet(n: number, side: number, ahead: number?): CFrame
	local at = self:Spot(Spot.offset(n) + side, ahead or 0)
	return CFrame.lookAt(at, at + self.way)
end

function Air:At(n: number, x: number, y: number, out: number): (Vector3, number)
	local top = self.tops[n]
	if not top then
		top = self:Spot(Spot.offset(n), 0).Y
		self.tops[n] = top
	end
	local at = self:Spot(Spot.offset(n) + x, out)
	local u = math.clamp((y - 9) / 10, 0, 1)
	local low = 1 - u * u * (3 - 2 * u)
	return Vector3.new(at.X, top + y + (at.Y - top) * low, at.Z), at.Y
end

return Air
