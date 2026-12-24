--!strict
--[[
	Rules: who is hit, what hangs in the air, what meets. Pure: the client shows with it before the server has answered.

	A place is { shape = "one" | "line" | "ring" | "land", x, z, tx, tz, reach, land, behind? }: from x, z towards tx, tz.
	A row is { key, x, z, size, natural, nature, land }.

		Rules.place(from, aim, size, options) -> place     options = { land, stuff, power }
		Rules.body(size, weather) -> size                  as whose trick it counts: in thunder one body larger
		Rules.share(place, x, z) -> 0..1 | nil             how far along the wave a spot lies; nil = not hit
		Rules.hits(place, rows, options) -> { row }  in the order in which it reaches them
		Rules.nearest(place, rows, woken, key?, nature?) -> row | nil     the one thing a kitten means
		Rules.gives(row, power) -> power | nil             what the thing casts itself
		Rules.hang(size, stuff) -> seconds
		Rules.touch(a, b) -> boolean                       two places that share ground
		Rules.moves(mine, theirs) -> "it" | "neck" | "me"  who comes when something is pulled or lifted
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Powers = require(ReplicatedStorage.Content.Powers)
local Config = require(script.Parent.Config)
local Natures = require(script.Parent.Natures)

local max, min, sqrt, clamp = math.max, math.min, math.sqrt, math.clamp

export type Place = {
	shape: string,
	x: number,
	z: number,
	tx: number,
	tz: number,
	reach: number,
	land: string,
	behind: boolean?,
}
export type Row = {
	key: string,
	x: number,
	z: number,
	size: number,
	natural: number,
	nature: string,
	land: string?,
}

local Rules = {}

function Rules.body(size: number, weather: string?): number
	return if weather == Config.THUNDER then min(3, size + 1) else size
end

function Rules.place(x: number, z: number, aimX: number, aimZ: number, size: number, options: any): Place
	local row = Powers.SHAPES[size + 1]
	local stuff = Config.STUFF[options.stuff or ""] or {}
	local reach = row.reach * (if row.shape == "land" then 1 else stuff.reach or 1)
	local dx, dz = aimX - x, aimZ - z
	local far = sqrt(dx * dx + dz * dz)
	if far < 0.01 then
		dx, dz, far = 0, -1, 1
	end
	-- One thing: the aim, cut to the reach. A line is always as long as it can be.
	local long = if row.shape == "one" then min(far, reach) else reach
	return {
		shape = row.shape,
		x = x,
		z = z,
		tx = x + dx / far * long,
		tz = z + dz / far * long,
		reach = reach,
		land = options.land,
		behind = stuff.behind,
	}
end

function Rules.share(place: Place, x: number, z: number, land: string?): number?
	if place.shape == "land" then
		if land and land ~= place.land then
			return nil
		end
		return min(1, sqrt((x - place.x) ^ 2 + (z - place.z) ^ 2) / place.reach)
	elseif place.shape == "ring" then
		local far = sqrt((x - place.x) ^ 2 + (z - place.z) ^ 2)
		return if far <= place.reach then far / place.reach else nil
	elseif place.shape == "one" then
		local far = sqrt((x - place.tx) ^ 2 + (z - place.tz) ^ 2)
		return if far <= Config.GRASP then far / Config.GRASP else nil
	end
	local dx, dz = (place.tx - place.x) / place.reach, (place.tz - place.z) / place.reach
	local along = (x - place.x) * dx + (z - place.z) * dz
	local aside = math.abs((x - place.x) * dz - (z - place.z) * dx)
	if aside > (Powers.SHAPES[2] :: any).width / 2 or along > place.reach then
		return nil
	elseif along < 0 and not (place.behind and along > -place.reach) then
		return nil
	end
	return math.abs(along) / place.reach
end

-- What can answer comes first when there are more than a cast may wake.
function Rules.hits(place: Place, rows: { Row }, options: any): { Row }
	local power, key = options.power, options.key
	local list = {}
	for _, row in rows do
		local share = Rules.share(place, row.x, row.z, row.land)
		if share then
			local rank = if row.key == key
				then 0
				elseif Natures.gives(row.nature, power) then 1
				elseif row.nature ~= "thing" then 2
				else 3
			table.insert(list, { row = row, share = share, rank = rank })
		end
	end
	table.sort(list, function(a, b)
		if a.rank ~= b.rank then
			return a.rank < b.rank
		elseif a.share ~= b.share then
			return a.share < b.share
		end
		return a.row.key < b.row.key
	end)
	local step = table.find({ "one", "line", "ring", "land" }, place.shape) :: number
	for i = #list, (Config.MOST[step] :: number) + 1, -1 do
		list[i] = nil
	end
	local stuff = Config.STUFF[options.stuff or ""] or {}
	table.sort(list, function(a, b)
		if a.share ~= b.share then
			return (a.share < b.share) ~= (stuff.backwards == true)
		end
		return a.row.key < b.row.key
	end)
	local out = {}
	for i, entry in list do
		out[i] = entry.row
	end
	if stuff.bounce and #out > 0 then
		local last, best, near = out[#out], nil, stuff.bounce
		for _, row in rows do
			local far = sqrt((row.x - last.x) ^ 2 + (row.z - last.z) ^ 2)
			if far < near and not table.find(out, row) then
				best, near = row, far
			end
		end
		if best then
			table.insert(out, best)
		end
	end
	return out
end

-- The one thing somebody reaches for: `key` if it is near enough, else the nearest to the aim that has not answered yet.
function Rules.nearest(
	place: Place,
	rows: { Row },
	woken: { [string]: boolean },
	key: string?,
	nature: string?
): Row?
	local best, score
	for _, row in rows do
		local far = sqrt((row.x - place.x) ^ 2 + (row.z - place.z) ^ 2)
		if
			far > 0.01
			and far <= place.reach + 2
			and not woken[row.key]
			and (not nature or row.nature == nature)
		then
			if row.key == key then
				return row
			end
			local off = sqrt((row.x - place.tx) ^ 2 + (row.z - place.tz) ^ 2)
				+ (if row.nature == "thing" then 4 else 0)
			if not score or off < score or (off == score and row.key < (best :: Row).key) then
				best, score = row, off
			end
		end
	end
	return best
end

-- A lamp hands the light on only while it is larger than it is by nature: somebody has poured Big into it.
function Rules.gives(row: Row, power: string): string?
	if row.nature == "lamp" and row.size <= row.natural then
		return nil
	end
	return Natures.gives(row.nature, power)
end

function Rules.hang(size: number, stuff: string?): number
	return Config.HANG[size + 1] * ((Config.STUFF[stuff or ""] or {}).hang or 1)
end

local function radius(place: Place): number
	return if place.shape == "one"
		then Config.GRASP
		elseif place.shape == "line" then (Powers.SHAPES[2] :: any).width / 2
		else place.reach
end

-- The nearest point of a place to a spot: a place is a disc, or a line with a width.
local function nearest(place: Place, x: number, z: number): (number, number)
	if place.shape == "one" then
		return place.tx, place.tz
	elseif place.shape ~= "line" then
		return place.x, place.z
	end
	local dx, dz = (place.tx - place.x) / place.reach, (place.tz - place.z) / place.reach
	local along =
		clamp((x - place.x) * dx + (z - place.z) * dz, if place.behind then -place.reach else 0, place.reach)
	return place.x + dx * along, place.z + dz * along
end

function Rules.touch(a: Place, b: Place): boolean
	if a.shape == "land" or b.shape == "land" then
		return a.land == b.land
	end
	-- Two lines: walk from one to the other until it no longer gets nearer.
	local ax, az = nearest(a, b.x, b.z)
	local bx, bz = nearest(b, ax, az)
	for _ = 1, 4 do
		ax, az = nearest(a, bx, bz)
		bx, bz = nearest(b, ax, az)
	end
	return sqrt((ax - bx) ^ 2 + (az - bz) ^ 2) <= radius(a) + radius(b)
end

function Rules.moves(mine: number, theirs: number): string
	return if theirs <= mine then "it" elseif theirs == mine + 1 then "neck" else "me"
end

-- What an air does to whoever moves in it: { lift, light, slow }, each 0 to 1.
function Rules.air(airs: { [string]: any }, x: number, z: number, now: number): (number, number, number)
	local lift, light, slow = 0, 0, 0
	for _, air in airs do
		if air.till > now and (air.power == "updraft" or air.power == "float" or air.power == "cloud") then
			local share = Rules.share(air, x, z)
			if share then
				local much = if air.shape == "land" then 0.6 else 1 - max(0, share - 0.7) / 0.3
				if air.power == "updraft" then
					lift = max(lift, if air.shape == "land" then 0.15 else much)
				elseif air.power == "float" then
					light = max(light, much)
				else
					slow = max(slow, if air.shape == "land" then 0 else much)
				end
			end
		end
	end
	return lift, light, slow
end

return Rules
