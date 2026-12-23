--[[
	Lawn: how the grass of a plot is painted, and where the little things in it grow. The recipes in Kit/lawn.luau draw it.

		Lawn.ring(share, count) -> { { x, z } }   a closed line around the middle, 1 = along the fence, rounder further in
		Lawn.tone(x, z, dark) -> 0xRRGGBB         the grass there; `dark` = the other mown line
		Lawn.worn(x, z) -> 0 to 1                 how much somebody walks there
		Lawn.shade(x, z) -> 0 to 1                how much stands over it
		Lawn.free(x, z, room) -> boolean          nothing else stands there
]]
local replicated = game:GetService("ReplicatedStorage")
local Ranch = require(replicated.Content.Ranch)
local Colour = require(replicated.Packages.Shape).Colour
local Stones = require(script.Parent.Stones)

local Lawn = {}

Lawn.HALF = 59.6

-- Calmer than any pet. Two mown tones, and what the meadow does to them in soft patches.
local FRESH, CUT = 0xA6E468, 0x86D058
local WARM, COOL = 0xD2EC72, 0x62C27C
local DEEP, SAND = 0x3E9E5C, 0xF2DDA0

-- What throws a soft shade on the grass: x, z, radius, how much.
local OVER = {
	{ Ranch.HILL.X, Ranch.HILL.Z, 21, 0.85 },
	{ Ranch.PAD.X, Ranch.PAD.Z, 7.5, 0.55 },
	{ Ranch.JAR.X, Ranch.JAR.Z, 6.5, 0.6 },
	{ Ranch.RULER.X, Ranch.RULER.Z, 5.5, 0.7 },
	{ Ranch.SEESAW.X, Ranch.SEESAW.Z, 7, 0.55 },
	{ Ranch.PILE.X, Ranch.PILE.Z, 9, 0.35 },
	{ Ranch.CRADLE.X, Ranch.CRADLE.Z, 4, 0.4 },
	{ -40, -6, 12, 0.6 }, -- the pond
	{ 51, 48, 9, 0.75 }, -- the two trees
	{ -53, 12, 7, 0.7 },
	{ -7.6, -60, 4.5, 0.7 }, -- the feet of the gate
	{ 7.6, -60, 4.5, 0.7 },
	{ 51.5, -49.5, 12.5, 0.3 }, -- the medal shelf: nothing grows in front of it
}

local function soft(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- A square with round corners, walked in even steps from the middle of the side towards the tower.
function Lawn.ring(share: number, count: number): { { number } }
	local h = Lawn.HALF * share
	local r = math.min(h, 8 + 20 * (1 - share))
	local straight, bow = 2 * (h - r), r * math.pi / 2
	local side = straight + bow
	local points = {}
	for i = 1, count do
		local at = ((i - 1) / count * 4) % 4
		local turn = math.floor(at)
		local along = (at - turn) * side - straight / 2 -- from the middle of a side to the middle of the next
		local x, z
		if along <= straight / 2 then
			x, z = along, -h
		else
			local a = (along - straight / 2) / math.max(r, 1e-6)
			x, z = straight / 2 + r * math.sin(a), -h + r - r * math.cos(a)
		end
		along += straight / 2
		for _ = 1, turn do
			x, z = -z, x
		end
		points[i] = { x, z }
	end
	return points
end

local function near(x: number, z: number): number
	local best = 1e9
	for _, path in Stones do
		for _, at in path do
			best = math.min(best, (at[1] - x) ^ 2 + (at[2] - z) ^ 2)
		end
	end
	return math.sqrt(best)
end

function Lawn.worn(x: number, z: number): number
	local path = 1 - soft((near(x, z) - 2.2) / 3.6)
	-- Through the gate everybody comes in: a trodden tongue that gets thinner.
	local tongue = 1
		- soft((math.sqrt(x * x + (math.min(0, z + 50) * 0.55) ^ 2 + math.max(0, z + 50) ^ 2) - 3) / 4.5)
	return math.max(path * 0.62, tongue)
end

function Lawn.shade(x: number, z: number): number
	local much = 0
	for _, at in OVER do
		local far = math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2) / at[3]
		much = math.max(much, at[4] * (1 - soft((far - 0.72) / 0.5)))
	end
	-- Along the fence the mower does not reach.
	local edge = Lawn.HALF - math.max(math.abs(x), math.abs(z))
	return math.max(much, 0.8 * (1 - soft(edge / 4.5)))
end

function Lawn.tone(x: number, z: number, dark: boolean?): number
	local wave = math.noise(x / 27 + 3.1, z / 27, 1.7) + 0.4 * math.noise(x / 11, z / 11 + 5.3, 4.2)
	local colour = if dark then CUT else FRESH
	colour = Colour.mix(colour, WARM, 0.7 * soft((wave - 0.02) / 0.5))
	colour = Colour.mix(colour, COOL, 0.6 * soft((-wave - 0.04) / 0.5))
	colour = Colour.mix(colour, SAND, 0.8 * Lawn.worn(x, z))
	return Colour.mix(colour, DEEP, 0.62 * Lawn.shade(x, z))
end

function Lawn.free(x: number, z: number, room: number): boolean
	if math.max(math.abs(x), math.abs(z)) > Lawn.HALF - 1.5 or near(x, z) < 2.6 + room then
		return false
	end
	for _, at in OVER do
		if (x - at[1]) ^ 2 + (z - at[2]) ^ 2 < (at[3] * 0.8 + room) ^ 2 then
			return false
		end
	end
	return true
end

return Lawn
