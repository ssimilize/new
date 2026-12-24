--[[
	Place: where the toys of the lagoon stand, in studs of the world, and what lies there and is stood on.

	  Place.X, Place.Z                     the middle of the land, and of her face
	  Place.face(x, z) -> studs | nil      the skin of Medusa's bell under this spot: for Land:RegisterTop
	  Place.deck(x, z) -> studs | nil      the two spoons of the bridge
	  Place.STEPS  { { x, z, r } }         the five gumdrops, small to large;  Place.GATE { x, y, z } over which the last one throws
	  Place.RIBS   { x }                   the five ribs across the ring road, from west to east;  Place.bridge(x, z) -> boolean
	  Place.FROG   { x, z }                he sits on the jar with the piano (client/Frog); Place.HIPPO on the one with the sock (client/Sock),
	                                       Place.AXOLOTL on the one with the goldfish (client/Fish)
	  Place.HEADS  { word }                the four on the jars, clockwise: jelly/<word>
	  Place.TUBS   { x, z }                around here somebody has the hiccups (server/Hiccups)
	  Place.MOUTH  { x, z, r }             Place.water(x, z) -> boolean     the lagoon itself, not the ponds of the land
	  Place.bay(x, z) -> boolean           Whale Bay and the strait to it: water that bounces, for whoever has brought its sea back
	  Place.step(x, z) -> 1..5 | nil       which gumdrop is this
]]

local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

local X, Z = Lands.ById.jelly.x, Lands.ById.jelly.z
local UP, RIM, HIGH = 12, 124, 30 -- her bell: world_jelly/Kit/floor
local THICK = 8.7 -- her skin stands so much over the dome it is drawn on: measured on the mesh
local BEND, FOOT = 0.86, 1.045 -- from here on her rim goes down to the water, as steep as one can walk
local SHORE = 300

local Place = {
	X = X,
	Z = Z,
	SHORE = SHORE,
	MOUTH = { x = X, z = Z - 91, r = 17 },
	BUBBLE = { x = X, y = 53, z = Z - 91, scale = 0.8 },
	COW = { x = X + 190, y = 169, z = Z - 210 }, -- on the highest slice; she looks to the middle
	STEPS = {
		{ x = X + 60, z = Z - 419, r = 10 },
		{ x = X + 60, z = Z - 441, r = 14 },
		{ x = X + 60, z = Z - 464, r = 18 },
		{ x = X + 60, z = Z - 489, r = 21 },
		{ x = X + 60, z = Z - 519, r = 25 },
	},
	GATE = { x = X + 60, z = Z - 612, high = 95 },
	FROG = { x = X - 340, z = Z - 340 },
	HIPPO = { x = X + 340, z = Z - 340 },
	AXOLOTL = { x = X + 345, z = Z + 335 },
	HEADS = { "hippo", "axolotl", "puffer", "frog" }, -- clockwise from the north
	TUBS = { x = X + 195, z = Z - 480 }, -- the shore side of the steaming tubs
	RIBS = { X - 52, X - 26, X, X + 26, X + 52 },
}

function Place.face(x: number, z: number): number?
	local dx, dz = x - X, z - Z
	local r = math.sqrt(dx * dx + dz * dz) / RIM
	if r > FOOT then
		return nil
	end
	local top = UP + HIGH * (1 - math.min(r, BEND) ^ 2.4) + THICK
	return top - (top - 2) * math.max(0, r - BEND) / (FOOT - BEND)
end

function Place.bridge(x: number, z: number): boolean
	return math.abs(x - X) < 80 and math.abs(z - Z - 330) < 24
end

-- 19 wide at the bowls, a handle of 7 between: the road over the strait is as wide as a horse everywhere.
function Place.deck(x: number, z: number): number?
	if math.abs(x - X) > 66 or math.abs(z - Z - 330) > 14 then
		return nil
	end
	return 11
end

function Place.water(x: number, z: number): boolean
	return (x - X) ^ 2 + (z - Z) ^ 2 < SHORE * SHORE
end

function Place.bay(x: number, z: number): boolean
	return (x - X) ^ 2 + (z - Z - 505) ^ 2 < 150 * 150
		or math.abs(x - X) < 62 and z - Z > SHORE - 40 and z - Z < 400
end

function Place.step(x: number, z: number): number?
	for n, one in Place.STEPS do
		if (x - one.x) ^ 2 + (z - one.z) ^ 2 < one.r * one.r then
			return n
		end
	end
	return nil
end

return Place
