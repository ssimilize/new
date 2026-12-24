--!strict
--[[
	Tide: how high the water stands. Everywhere at 0, only a basin of this list can run dry for a while (the lagoon in the Long
	Breath). The land does not know why: whoever has the clock gives it, on both sides, so nothing is sent and all agree.

		Tide.Register(id, fn(unix) -> 0..1 | nil)      how much of the water of this basin is away
		Tide.level(id, now) -> studs                   0, or below
		Tide.at(x, z, now) -> studs                    the surface of the water there, if the ground lies lower
		Tide.In(basin, x, z) -> boolean

	The edge of a basin that lies in open water is a standing wall of water: under the bridge of the lagoon the bay looks in.
]]

local Tide = {}

export type Basin = { id: string, land: string, x: number, z: number, r: number, low: number }

-- r: the circle; low: its deepest floor, a whole number of voxels
Tide.List = {
	{ id = "lagoon", land = "jelly", x = 0, z = 1300, r = 322, low = -16 },
} :: { Basin }
Tide.ById = {} :: { [string]: Basin }
for _, basin in Tide.List do
	Tide.ById[basin.id] = basin
end

local clocks: { [string]: (number) -> number } = {}

function Tide.Register(id: string, fn: ((number) -> number)?)
	assert(Tide.ById[id], "no such basin: " .. tostring(id))
	clocks[id] = fn :: any
end

function Tide.level(id: string, now: number): number
	local clock = clocks[id]
	return if clock then Tide.ById[id].low * math.clamp(clock(now), 0, 1) else 0
end

function Tide.In(basin: Basin, x: number, z: number): boolean
	return (x - basin.x) ^ 2 + (z - basin.z) ^ 2 < basin.r * basin.r
end

function Tide.at(x: number, z: number, now: number): number
	for _, basin in Tide.List do
		if clocks[basin.id] and Tide.In(basin, x, z) then
			return Tide.level(basin.id, now)
		end
	end
	return 0
end

return Tide
