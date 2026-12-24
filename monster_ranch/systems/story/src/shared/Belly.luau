--!strict
--[[
	Belly: the whale of Whale Bay from inside, as numbers. When the sea is back she swims round in it with her mouth open, and one rides in,
	past twelve ribs, and out at her back door. Her place goes by the clock of the world, so friends meet the same whale. All numbers count
	from her middle, her mouth is +z.

	  Belly.at(now, middle) -> CFrame     where she is; middle = the bay
	  Belly.round(now) -> radians         the same as an angle
	  Belly.UP, DECK                      her middle over the water; her tongue below her middle
	  Belly.inner(z) -> studs             how wide she is inside
	  Belly.half(z) -> studs | nil        half the width of the tongue; nil: it is not there
	  Belly.ground(x, z) -> studs | nil   for Mount:Frames, over the tongue: it ends in the water at both doors
	  Belly.back(x, z) -> studs | nil     the same from her middle, for who comes down on her back
	  Belly.IN, OUT { half, low, high }   the rooms of these two; IN.mid = its middle on her axis: it ends exactly at her two doors
	  Belly.beside(x, z) -> -1 | 0 | 1    she runs against the wall of this side
	  Belly.RIBS { z }                    from the mouth to the back door
	  Belly.passed(from, to) -> { n }     the ribs between two places
]]

local RADIUS, FAST = 44, 0.11 -- of her circle; radians a second
local FRONT, BACK = 102, -96
local INNER = { { -97, 35 }, { -86, 40 }, { -50, 52 }, { 0, 59 }, { 52, 59 }, { 90, 54 }, { 104, 53 } }

local OUTER = { { -97, 36 }, { -86, 42 }, { -50, 55 }, { 0, 65 }, { 52, 67 }, { 90, 62 }, { 100, 53 } }

local Belly = {
	RADIUS = RADIUS,
	FAST = FAST,
	UP = 24.6,
	DECK = -24,
	RIBS = {} :: { number },
	IN = { half = 99, mid = 3, low = -24, high = 44 }, -- as low as a house swims
	OUT = { half = 100, low = 26, high = 130 },
}

for n = 1, 12 do
	Belly.RIBS[n] = 78 - (n - 1) * 14
end

function Belly.round(now: number): number
	return now * FAST % (2 * math.pi)
end

function Belly.at(now: number, middle: Vector3): CFrame
	local k = Belly.round(now)
	return CFrame.new(
		middle.X + math.cos(k) * RADIUS,
		Belly.UP + 0.5 * math.sin(now * 0.9),
		middle.Z + math.sin(k) * RADIUS
	) * CFrame.Angles(0, -k, 0)
end

local function along(line: { { number } }, z: number): number
	for i = 2, #line do
		local a, b = line[i - 1], line[i]
		if z <= b[1] then
			return a[2] + (b[2] - a[2]) * math.clamp((z - a[1]) / (b[1] - a[1]), 0, 1)
		end
	end
	return line[#line][2]
end

function Belly.inner(z: number): number
	return along(INNER, z)
end

function Belly.back(x: number, z: number): number?
	local r = along(OUTER, z)
	return if math.abs(z) > 98 or math.abs(x) > r * 0.8 then nil else math.sqrt(r * r - x * x)
end

function Belly.half(z: number): number?
	if z > FRONT or z < BACK then
		return nil
	end
	return math.sqrt((Belly.inner(z) - 3) ^ 2 - Belly.DECK ^ 2)
end

function Belly.ground(x: number, z: number): number?
	local half = Belly.half(z)
	if not half or math.abs(x) > half + 3 then
		return nil
	end
	-- Her lip is under water: one swims onto it.
	return if z > FRONT - 14 then -2 * ((z - FRONT + 14) / 14) ^ 2 else 0
end

function Belly.beside(x: number, z: number): number
	local half = Belly.half(z)
	return if not half or math.abs(x) < half - 2 then 0 elseif x < 0 then -1 else 1
end

function Belly.passed(from: number, to: number): { number }
	local list = {}
	for n, z in Belly.RIBS do
		if (from - z) * (to - z) <= 0 and from ~= to and to ~= z then
			table.insert(list, n)
		end
	end
	return list
end

return Belly
