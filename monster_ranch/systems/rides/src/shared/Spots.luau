--!strict
--[[
	Spots: where things of rides stand on every ranch, in the frame of the plot (content/Ranch.luau), and where a giant
	cannot walk.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Sky = require(ReplicatedStorage.Content.Sky)

local Spots = {}

Spots.LINE = Vector3.new(4, 0, 73) -- the middle of the washing line, on the way to the giants' meadow
Spots.LINE_HALF = 14
Spots.LINE_HIGH = 9 -- where it hangs while nobody comes
Spots.POND = Vector3.new(-40, 0, -6)
Spots.POND_RADIUS = 8.5
Spots.START = Vector3.new(-25, 0, -15)
Spots.FINISH = Vector3.new(29, 0, -15)
Spots.LANE = 3.1 -- studs from lane to lane
Spots.SIGN = Vector3.new(-25, 0, -24.5) -- the sign with the flag at the start

-- { x, z, radius } on a plot, and in the world: a giant walks around them.
local HERE = {
	{ Ranch.HILL.X, Ranch.HILL.Z, 14 },
	{ Ranch.JAR.X, Ranch.JAR.Z, 5 },
	{ Ranch.SEESAW.X, Ranch.SEESAW.Z, 9 },
}
local THERE = { { 0, 0, 66 } }

local function round(at: Vector3, x: number, z: number, radius: number): Vector3
	local way = Vector3.new(at.X - x, 0, at.Z - z)
	local far = way.Magnitude
	if far >= radius then
		return at
	end
	local out = if far > 0.01 then way / far else Vector3.xAxis
	return Vector3.new(x + out.X * radius, at.Y, z + out.Z * radius)
end

-- The nearest place to `at` where she may stand. World; `reach`: how far from the tower the lawn goes.
function Spots.free(at: Vector3, reach: number): Vector3
	local out = at
	for _, row in THERE do
		out = round(out, row[1], row[2], row[3])
	end
	local plot = Sky.plot(Spots.slot(out))
	local inside = plot:PointToObjectSpace(out)
	for _, row in HERE do
		inside = round(inside, row[1], row[2], row[3])
	end
	out = plot * inside
	local flat = Vector3.new(out.X, 0, out.Z)
	if flat.Magnitude > reach then
		out = flat.Unit * reach + Vector3.new(0, out.Y, 0)
	end
	return out
end

-- The ranch closest to a place of the world.
function Spots.slot(at: Vector3): number
	local turn = math.atan2(at.Z, at.X) / (2 * math.pi) * Sky.PLOTS
	return math.floor(turn + 0.5) % Sky.PLOTS + 1
end

-- Feet of a runner, in the frame of the plot. share 0 is the start, 1 the finish.
function Spots.runner(lane: number, share: number): Vector3
	return Spots.START:Lerp(Spots.FINISH, share) + Vector3.new(0, 0, (lane - 3) * Spots.LANE)
end

return Spots
