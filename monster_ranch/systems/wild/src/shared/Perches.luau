--!strict
--[[
	Perches: the places where a family sits, hangs or floats that are not on the ground (design/wild/lands, "Four floors"). A pure
	function of the land, the same on both sides: the wire tells only x and z, how high that is the client finds here.

		Perches.of(Land, herd) -> { up = { [size] = { spot } }, bed = { spot } } | nil     herd = { line, land, homeX, homeZ, r }
			spot = { x, z, r, ox, oz, key?, high? }      its place, where it looks, where one stands before leaping up; key = the
			thing it hangs on (it may be in somebody's pocket); high = too high to notice anybody
		Perches.eave(Land, x, z) -> y | nil, roof y | nil       of the cottage nearest to this place
		Perches.lamp(Land, land, x, z) -> y, distance           the lamp of the beanstalk nearest to it
		Perches.mound(land) -> { x, z, r, line } | nil          a hill that is none: somebody has slept there so long that grass grew over it
		Perches.top(Land, land, x, z) -> y | nil                 how high one stands on it (Land:RegisterTop), a climb for a kitten
		Perches.pockets(land) -> { { x, z, r, studs, n } }      the pockets sewn on the quilt; studs = how tall whoever lives in it is
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)

type Any = any

local Perches = {}

local sin, cos, atan2, sqrt, rad = math.sin, math.cos, math.atan2, math.sqrt, math.rad

local COTTAGE, LAMPS = "toon/cottage", "toon/isle_lamp"
local EAVE, ROOF, BRIM = 10, 13.5, 11.2 -- of a cottage at scale 1: the edge of its hat, where somebody lies on it, how far it stands out
local BULBS = { { -9, -17, 3 }, { 0, -25, -4 }, { 8.5, -20, 4 } } -- in the frame of the isle of lamps

local function facing(dx: number, dz: number): number
	return atan2(-dx, -dz)
end

local function cottages(Land: Any, x: number, z: number, reach: number): { Any }
	local found = {}
	for _, row in Land:Things(x, z, reach) do
		if row.recipe == COTTAGE then
			table.insert(found, row)
		end
	end
	return found
end

function Perches.eave(Land: Any, x: number, z: number): (number?, number?)
	local best: Any, near = nil, 1e9
	for _, row in cottages(Land, x, z, 24) do
		local d = (row.x - x) ^ 2 + (row.z - z) ^ 2
		if d < near then
			best, near = row, d
		end
	end
	if not best then
		return nil, nil
	end
	local y = Land:Place(best).Position.Y
	return y + EAVE * best.scale, y + ROOF * best.scale
end

local bulbs: { [string]: { Vector3 } } = {}
local function lamps(Land: Any, land: string): { Vector3 }
	if not bulbs[land] then
		local list = {}
		for _, row in Land:Rows(land) do
			if row.recipe == LAMPS then
				local place = Land:Place(row)
				for _, at in BULBS do
					table.insert(list, place * (Vector3.new(at[1], at[2], at[3]) * row.scale))
				end
			end
		end
		bulbs[land] = list
	end
	return bulbs[land]
end

function Perches.lamp(Land: Any, land: string, x: number, z: number): (number, number)
	local y, near = 0, 1e9
	for _, at in lamps(Land, land) do
		local d = sqrt((at.X - x) ^ 2 + (at.Z - z) ^ 2)
		if d < near then
			y, near = at.Y, d
		end
	end
	return y, near
end

-- Pockets of the quilt: every herd of Mochibun has a row of them. From the middle of the land; r in degrees as everywhere, 0 = north.
local POCKETS = {
	plush = {
		{ x = -132, z = 158, r = 200, studs = 2, n = 4 },
		{ x = -110, z = 146, r = 160, studs = 2, n = 4 },
		{ x = -100, z = -186, r = 180, studs = 8, n = 4 },
	},
}
Perches.ROOM = 0.98 -- studs between two in a pocket, for each stud of their height

local sewn: { [string]: { Any } } = {}
function Perches.pockets(land: string): { Any }
	if not sewn[land] then
		local list, home = {}, Lands.ById[land]
		for _, one in POCKETS[land] or {} do
			table.insert(list, {
				x = home.x + one.x,
				z = home.z + one.z,
				r = rad(one.r),
				studs = one.studs,
				n = one.n,
			})
		end
		sewn[land] = list
	end
	return sewn[land]
end

-- The hill that is none (page Toon, herds). WIDE, LONG, HIGH: of the grass on its back, by the height of a hill.
local MOUNDS = { toon = { x = 430, z = 430, r = 135, line = "budling" } }
Perches.WIDE, Perches.LONG, Perches.HIGH = 0.6, 0.72, 0.6
local TALL = 96

local lies: { [string]: Any } = {}
function Perches.mound(land: string): Any
	if lies[land] == nil then
		local one, home = MOUNDS[land], Lands.ById[land]
		lies[land] = if one
			then {
				x = home.x + one.x,
				z = home.z + one.z,
				r = rad(one.r),
				line = one.line,
				studs = TALL,
				reach = TALL * math.max(Perches.LONG, Perches.WIDE) + 2,
			}
			else false
	end
	return lies[land] or nil
end

-- The form of the grass on its back, by its height: how high, and how far out it reaches there (1 = as far as the oval). front = the
-- cosine of the angle from its face; d = how far out, 0 to 1 of the reach, or of the oval if `whole`. In front the turf ends high over
-- its forehead, like a blanket somebody has pulled up to the ears: whoever walks round the hill suddenly stands before a face.
function Perches.turf(front: number, d: number, whole: boolean?): (number, number)
	local open = math.max(0, front) ^ 5
	local shut = 1 - 0.46 * open
	local out = math.min(1, if whole then d / shut else d)
	local back, lifted = (1 - out ^ 2.4) ^ 0.8, open * out ^ 3
	return Perches.HIGH * (back + (0.84 - back) * lifted), shut
end

function Perches.top(Land: Any, land: string, x: number, z: number): number?
	local one = Perches.mound(land)
	if not one then
		return nil
	end
	local dx, dz = x - one.x, z - one.z
	local ahead, side = -sin(one.r) * dx - cos(one.r) * dz, cos(one.r) * dx - sin(one.r) * dz
	side, ahead = side / (Perches.WIDE * TALL), ahead / (Perches.LONG * TALL)
	local d = sqrt(side * side + ahead * ahead)
	if d >= 1 then
		return nil
	end
	local high, shut = Perches.turf(if d > 0 then ahead / d else 0, d, true)
	if d >= shut then
		return nil -- before its face: here one looks it in the eye
	end
	one.floor = one.floor or Land:Floor(one.x, one.z)
	return one.floor + TALL * high
end

local find: { [string]: (Any, Any, Any) -> () } = {}

-- Wet socks on the roofs of the washing street: horses head down from the eaves, a house over a whole roof.
function find.inklet(Land, herd, found)
	local eaves, roofs = {}, {}
	for _, row in cottages(Land, herd.homeX, herd.homeZ, herd.r + 30) do
		local place = Land:Place(row)
		table.insert(roofs, {
			x = row.x,
			z = row.z,
			r = facing(place.LookVector.X * -1, place.LookVector.Z * -1),
			key = row.key,
		})
		for side, a in { 42, -42, 180 } do
			local d = place:VectorToWorldSpace(Vector3.new(sin(rad(a)), 0, cos(rad(a))))
			local spot = {
				x = row.x + d.X * BRIM * row.scale,
				z = row.z + d.Z * BRIM * row.scale,
				r = facing(d.X, d.Z),
				ox = row.x + d.X * (BRIM * row.scale + 8),
				oz = row.z + d.Z * (BRIM * row.scale + 8),
				key = row.key,
				order = side * 100 + #roofs,
			}
			table.insert(eaves, spot)
		end
		local roof = roofs[#roofs]
		roof.ox, roof.oz = row.x - sin(roof.r) * 26 * row.scale, row.z - cos(roof.r) * 26 * row.scale
	end
	-- One on every roof before there are two on one.
	table.sort(eaves, function(a, b)
		return a.order < b.order
	end)
	-- The big ones take the roofs from the end, the small ones the eaves from the beginning.
	local back = {}
	for i = #roofs, 1, -1 do
		table.insert(back, roofs[i])
	end
	if #roofs > 0 then
		found.up = { [0] = eaves, [1] = eaves, [2] = back }
	end
end

-- By day they sleep in the lamps that hang under the isles over the beanstalk, and come down at night as falling stars.
function find.cometkit(Land, herd, found)
	local bed = {}
	for i, at in lamps(Land, herd.land) do
		table.insert(bed, { x = at.X, z = at.Z, ox = at.X, oz = at.Z, r = i * 2.4, high = true, most = 1 })
	end
	if #bed > 0 then
		found.bed = bed
		-- Far from where they play: who stands here wakes the herd, too.
		local x, z = 0, 0
		for _, spot in bed do
			x, z = x + spot.x / #bed, z + spot.z / #bed
		end
		found.also = { x = x, z = z }
	end
end

function find.mochibun(_, herd, found)
	local spots, tall = {}, 1
	for _, pocket in Perches.pockets(herd.land) do
		if (pocket.x - herd.homeX) ^ 2 + (pocket.z - herd.homeZ) ^ 2 < (herd.r + 30) ^ 2 then
			tall = pocket.studs
			local fx, fz = -sin(pocket.r), -cos(pocket.r)
			for i = 1, pocket.n do
				local side = (i - (pocket.n + 1) / 2) * Perches.ROOM * pocket.studs
				local x, z = pocket.x - fz * side, pocket.z + fx * side
				table.insert(spots, {
					x = x,
					z = z,
					r = pocket.r,
					ox = x + fx * 1.5 * pocket.studs,
					oz = z + fz * 1.5 * pocket.studs,
				})
			end
		end
	end
	if #spots > 0 then
		found.up = { [if tall < 5 then 0 else 1] = spots }
		found.bed = spots
	end
end

-- Balloons: each over its own button on the quilt, far enough from the next that no two strings meet.
function find.drizzlet(_, herd, found)
	local function ring(studs: number, n: number): { Any }
		local spots = {}
		for i = 0, n - 1 do
			local a, d = i * 2.39996 + 0.6, 1.9 * studs * sqrt(i + 0.7)
			local x, z = herd.homeX + cos(a) * d, herd.homeZ + sin(a) * d
			if herd.good == nil or herd.good(x, z) then
				table.insert(spots, { x = x, z = z, ox = x, oz = z, r = a })
			end
		end
		return spots
	end
	found.up = { [0] = ring(3, 12), [1] = ring(8, 14), [2] = ring(26, 6) }
end

function Perches.of(Land: Any, herd: Any): Any
	local fn = find[herd.line]
	if not fn or herd.guest or herd.own or herd.alone or Lands.ById[herd.land] == nil then
		return nil
	end
	local found: Any = {}
	fn(Land, herd, found)
	return if found.up or found.bed then found else nil
end

return Perches
