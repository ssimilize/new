--!strict
--[[
	Rules: where a leap goes, how it flies, where its stars hang. Pure, and the same on both sides: the client flies before the
	server has answered.

		Rules.flight(options) -> Flight      options = { seesaw = { x, y, z, seam, to, land }, size, off, aim?, seed, ground }
		      ground = { Height(x, z) -> studs, free(x, z) -> boolean }
		Rules.at(flight, t, aside) -> Vector3          t = seconds since the throw, aside = studs she steers, -SIDE to SIDE
		Rules.way(land, to) -> dx, dz, land id         which way a seesaw throws: over its seam, or, as long as the land behind it is
		                                               folded (Lands.open), the other way, back over its own
		Rules.heading(flight) -> Vector3               where she flies to, level, one long
		Rules.free(Land, x, z) -> boolean
		Rules.stars(flight) -> { { t, aside, up, line } }     in the order in which they come, at most MOST
		Rules.quality(off) -> 1 perfect | 2 good | 3

	Height: thrown steeply, the top early, and in the end level: she touches the ground like a runner, not like a stone.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)

local pi, sin, cos, clamp, abs, floor = math.pi, math.sin, math.cos, math.clamp, math.abs, math.floor

export type Flight = {
	id: number,
	seam: string,
	land: string, -- where it ends
	over: string, -- the land behind the seam
	size: number,
	quality: number,
	seed: number,
	seconds: number,
	high: number,
	fx: number,
	fy: number,
	fz: number,
	tx: number,
	ty: number,
	tz: number,
}

local Rules = {
	SIDE = 16,
	MOST = 60,
	-- By size of who jumps on the other end
	THROW = {
		{ far = 300, high = 80, seconds = 8 },
		{ far = 460, high = 125, seconds = 9 },
		{ far = 760, high = 200, seconds = 10 },
		{ far = 1080, high = 330, seconds = 12 },
	},
	PERFECT = 90, -- milliseconds beside it
	GOOD = 260,
	STARS = { 60, 48, 36 }, -- hanging in the air, by quality
	THROWN = { 24, 16, 8 }, -- for the throw itself, by quality: with 36 caught 60, with 24 caught 40, and the late one is paid for the laugh
	TOP = 0.4, -- share of the time until the top
	EDGE = 70, -- studs from the end of the map in which nobody comes down
}

function Rules.quality(off: number): number
	local far = abs(off)
	return if far <= Rules.PERFECT then 1 elseif far <= Rules.GOOD then 2 else 3
end

-- The place nearest to x, z where one can come down: round and round, further out each time.
local function clear(x: number, z: number, land: string, free: (number, number) -> boolean): (number, number)
	for ring = 0, 9 do
		for i = 0, if ring == 0 then 0 else 7 do
			local a = i / 8 * 2 * pi + ring
			local px, pz = floor(x + cos(a) * ring * 18 + 0.5), floor(z + sin(a) * ring * 18 + 0.5)
			if Lands.at(px, pz) == land and free(px, pz) then
				return px, pz
			end
		end
	end
	return x, z
end

-- Can somebody come down here? `Land` is the system, on either side.
function Rules.free(Land: any, x: number, z: number): boolean
	if Land:Floor(x, z) < 1 or Land:Slope(x, z) > 0.45 then
		return false
	end
	for _, thing in Land:Things(x, z, 40) do
		local room = 6 + ({ 2, 6, 18, 60 })[thing.natural + 1]
		if (thing.x - x) ^ 2 + (thing.z - z) ^ 2 < room * room then
			return false
		end
	end
	return true
end

function Rules.way(land: string, to: string): (number, number, string)
	local near, far = Lands.ById[land], Lands.ById[to]
	local dx, dz = far.at[1] - near.at[1], far.at[2] - near.at[2]
	if Lands.open(to) then
		return dx, dz, to
	end
	return -dx, -dz, land
end

function Rules.flight(options: any): Flight
	local seesaw, size, ground = options.seesaw, options.size, options.ground
	local row, quality = Rules.THROW[size + 1], Rules.quality(options.off)
	local dx, dz, to = Rules.way(seesaw.land, seesaw.to)
	local next = Lands.ById[to]
	local x, z = seesaw.x + dx * row.far, seesaw.z + dz * row.far
	local over = next
	if size == 3 then
		-- Beyond the next land: straight on, or into its neighbour at the side she looks to. At the end of the map only that is left.
		local straight, right, left
		for _, other in Lands.List do
			if not Lands.open(other.id) then
				continue
			end
			local ox, oz = other.at[1] - next.at[1], other.at[2] - next.at[2]
			if ox == dx and oz == dz then
				straight = other
			elseif ox == -dz and oz == dx then
				right = other
			elseif ox == dz and oz == -dx then
				left = other
			end
		end
		local goal = if options.aim == "left" then left elseif options.aim == "right" then right else straight
		if not goal and next.id == seesaw.land then
			goal = straight or right or left -- thrown back: a Hill is over her own land and in the one behind before she knows it
		end
		if goal and goal == straight then
			next = goal
			x, z = goal.x - dx * Lands.SIDE * 0.28, goal.z - dz * Lands.SIDE * 0.28
		elseif goal then
			next = goal
			local gx, gz = goal.at[1] - over.at[1], goal.at[2] - over.at[2]
			x, z = goal.x - gx * Lands.SIDE * 0.3 - dx * 120, goal.z - gz * Lands.SIDE * 0.3 - dz * 120
		end
	end
	local rim = Lands.HALF - Rules.EDGE
	x, z = clamp(x, -rim, rim), clamp(z, -rim, rim)
	x, z = clear(x, z, next.id, ground.free)
	return {
		id = options.id or 0,
		seam = seesaw.seam,
		land = next.id,
		over = over.id,
		size = size,
		quality = quality,
		seed = options.seed,
		seconds = row.seconds,
		high = row.high * (if quality == 1 then 1.15 else 1),
		fx = seesaw.x,
		fy = seesaw.y,
		fz = seesaw.z,
		tx = x,
		ty = ground.Height(x, z),
		tz = z,
	}
end

function Rules.heading(flight: Flight): Vector3
	local flat = Vector3.new(flight.tx - flight.fx, 0, flight.tz - flight.fz)
	return if flat.Magnitude > 0.01 then flat.Unit else -Vector3.zAxis
end

-- 0 at both ends, 1 at the top; steep at the start, level at the end.
local function rise(u: number): number
	local top = Rules.TOP
	if u < top then
		return sin(u / top * pi / 2)
	end
	return 0.5 + 0.5 * cos((u - top) / (1 - top) * pi)
end

function Rules.at(flight: Flight, t: number, aside: number): Vector3
	local u = clamp(t / flight.seconds, 0, 1)
	-- Fast out of the seesaw, and still running at the end.
	local go = u + 0.09 * sin(u * pi * 2) / 2
	local ahead = Rules.heading(flight)
	-- At both ends nobody steers: she starts at the seesaw and comes down where it is clear.
	local side = aside * clamp(u / 0.1, 0, 1) * clamp((1 - u) / 0.12, 0, 1)
	return Vector3.new(
		flight.fx + (flight.tx - flight.fx) * go - ahead.Z * side,
		flight.fy + (flight.ty - flight.fy) * go + flight.high * rise(u),
		flight.fz + (flight.tz - flight.fz) * go + ahead.X * side
	)
end

-- Lines of stars that wind from side to side, each line one shape, with a breath between them.
function Rules.stars(flight: Flight): { any }
	local rng = Rng.new(flight.seed)
	local list, count = {}, Rules.STARS[flight.quality]
	local lines = floor(count / 12)
	local from, till = flight.seconds * 0.12, flight.seconds * 0.88
	local each = (till - from) / lines
	local side = if rng:Chance(0.5) then 1 else -1
	for line = 1, lines do
		local shape, wide = rng:Int(1, 4), Rules.SIDE * (0.55 + rng:Next() * 0.35)
		for i = 0, 11 do
			local u = i / 11
			local aside, up = 0, 0
			if shape == 1 then -- a slope from side to side
				aside = side * wide * (1 - 2 * u)
			elseif shape == 2 then -- a wave
				aside = side * wide * sin(u * pi * 2)
			elseif shape == 3 then -- a bow, out and back
				aside = side * wide * sin(u * pi)
			else -- a staircase of three steps
				aside = side * wide * (floor(u * 2.99) - 1)
				up = floor(u * 2.99) * 1.5
			end
			table.insert(
				list,
				{ t = from + each * (line - 1) + each * 0.72 * u, aside = aside, up = up, line = line }
			)
		end
		side = -side
	end
	return list
end

return Rules
