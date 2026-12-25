--[[
	Wash: Mizzle's Hollow as numbers, in the frame of shared/Hollow (+z is the way out). Inside her clouds are washed: a machine with a face stands
	at the back, its tongue is the way up into the drum; ropes go across, and on them hangs what is clean and rains. Pure.

		Wash.height(x, z) -> y          the floor, the tongue, the bowl of the drum
		Wash.MACHINE                    { z, y, r, deep }: its front, the middle of the round door, how wide and how deep the drum is
		Wash.MAT                        { x, z, r }: whoever stands there sends in who follows her
		Wash.LAMBS                      five of them: { x, z, turn, rain }, where they stand about, grey, and what each rains when it is clean
		Wash.KINDS                      lamb1..5: what may come out with her
		Wash.push(x, z, r) -> x, z, deep    out of the machine; only its mouth is open. deep = how far it was pushed, 0 = not
		Wash.drum(x, z) -> boolean      stands in the drum
		Wash.puddle(x, z) -> n | nil    stands in one of the PUDDLES { x, z, r }: out of these it rains upwards
		Wash.button(x, z) -> n | nil    leans against the quilt under one of its buttons (they hold the lining at BUTTON.y); 1 to 12 round the wall
		Wash.PEGS                       { x, y, z } each: where it hangs when it is clean; 6 and 7 for two socks
		Wash.Throws, Shy, Crumbs, ROOF  as in shared/Deep
]]

type Any = any

local MACHINE = { z = -43, y = 12.5, r = 9.5, deep = 13, wide = 17, tall = 31, hinge = 13 }
local TONGUE = { wide = 6.4, from = -33 }

local Wash = {
	WALL = 57.4,
	ROOF = 41,
	MACHINE = MACHINE,
	TALL = MACHINE.tall, -- so high push counts
	TONGUE = TONGUE,
	KINDS = { "lamb1", "lamb2", "lamb3", "lamb4", "lamb5" },
	LASTS = 900,
	MAT = { x = 0, z = -30, r = 9 },
	LAMBS = {
		{ x = -16, z = 12, turn = 40, rain = "hearts" },
		{ x = 14, z = 2, turn = -70, rain = "sparkle" },
		{ x = -28, z = -16, turn = 110, rain = "petals" },
		{ x = 34, z = -14, turn = -120, rain = "splash" },
		{ x = 12, z = 31, turn = 200, rain = "feathers" },
	},
	PEGS = {
		{ x = -30, y = 20, z = -8 },
		{ x = -15, y = 17.4, z = -9 },
		{ x = 0, y = 16.4, z = 3 },
		{ x = 15, y = 17.4, z = -9 },
		{ x = 30, y = 20, z = -8 },
		{ x = -22, y = 21, z = 16 },
		{ x = -18.6, y = 20.6, z = 16 },
	},
}

Wash.PUDDLES = { { x = 4, z = 14, r = 5 }, { x = -14, z = -3, r = 4 }, { x = 25, z = -24, r = 4.5 } }
Wash.BUTTON = { many = 12, y = 9.5, far = 49, wide = 5 }

function Wash.puddle(x: number, z: number): number?
	for n, one in Wash.PUDDLES do
		if (x - one.x) ^ 2 + (z - one.z) ^ 2 < one.r ^ 2 then
			return n
		end
	end
	return nil
end

function Wash.button(x: number, z: number): number?
	local b, far = Wash.BUTTON, math.sqrt(x * x + z * z)
	if far < b.far then
		return nil
	end
	local step = 2 * math.pi / b.many
	local n = math.floor(math.atan2(z, x) % (2 * math.pi) / step) -- each in the middle of its twelfth
	local a = (n + 0.5) * step
	return if (x - math.cos(a) * far) ^ 2 + (z - math.sin(a) * far) ^ 2 < b.wide ^ 2 then n + 1 else nil
end

function Wash.height(x: number, z: number): number
	local far = math.sqrt(x * x + z * z)
	-- Cushions under the felt.
	local floor = 0.5 + 0.35 * math.sin(x * 0.21 + 1) * math.cos(z * 0.19)
	floor += 2 * math.clamp((far - 46) / 11, 0, 1) ^ 2 * math.clamp((40 - z) / 16, 0, 1)
	local m = MACHINE
	if z < m.z + 0.4 and math.abs(x) < m.wide then
		return if math.abs(x) < m.r - 0.6 then m.y - math.sqrt((m.r - 0.5) ^ 2 - x * x) else m.tall
	elseif math.abs(x) < TONGUE.wide and z < TONGUE.from then
		local t = (TONGUE.from - z) / (TONGUE.from - m.z)
		local lip = m.y - math.sqrt((m.r - 0.5) ^ 2 - x * x)
		return floor + (lip - floor) * t * t * (3 - 2 * t)
	end
	return floor
end

function Wash.drum(x: number, z: number): boolean
	return z < MACHINE.z - 1 and math.abs(x) < MACHINE.r
end

function Wash.push(x: number, z: number, r: number): (number, number, number)
	local m = MACHINE
	r = math.min(r, 5)
	local front = m.z + 1.5 + r
	if z >= front or math.abs(x) >= m.wide + r then
		return x, z, 0
	end
	local wide = math.max(1, TONGUE.wide - r * 0.5)
	if math.abs(x) <= wide + 0.8 then -- on its tongue, in its mouth
		local u, v = math.clamp(x, -wide, wide), math.max(z, m.z - m.deep + 2 + r)
		return u, v, math.abs(u - x) + math.abs(v - z)
	end
	local side = m.wide + r - math.abs(x)
	if side < front - z then
		return x + math.sign(x) * side, z, side
	end
	return x, front, front - z
end

function Wash.over(): boolean
	return false
end

-- Tubs full of foam: they throw one up. In the form of Hollow.things.
Wash.Throws = {
	{ x = -27, z = 26, r = 8.4, high = 5.4, throw = 60, turn = 0 },
	{ x = 30, z = 24, r = 8.4, high = 5.4, throw = 60, turn = 40 },
	{ x = -42, z = -4, r = 8.4, high = 5.4, throw = 64, turn = 80 },
	{ x = 43, z = 4, r = 8.4, high = 5.4, throw = 64, turn = 120 },
}
Wash.Shy = { { x = -25, z = -35 }, { x = 25, z = -35 } }
Wash.Crumbs = {
	{ "suds/basket", -39, 33, 40, 1 },
	{ "suds/box", 24, -40, -20, 1 },
	{ "suds/box", 46, 22, -70, 0.7 },
	{ "suds/peg", -12, 27, 60, 1 },
	{ "suds/peg", 23, 10, 200, 1.1 },
	{ "suds/peg", -36, 14, 130, 0.9 },
	{ "suds/iron", -40, -26, 60, 1 },
	{ "suds/puddle", Wash.PUDDLES[1].x, Wash.PUDDLES[1].z, 20, 1 },
	{ "suds/puddle", Wash.PUDDLES[2].x, Wash.PUDDLES[2].z, 140, 0.8 },
	{ "suds/puddle", Wash.PUDDLES[3].x, Wash.PUDDLES[3].z, 260, 0.9 },
} :: { Any }

function Wash.names(): { string }
	local out, seen = {}, {}
	for _, name in
		{
			"walls",
			"seams",
			"roof",
			"floor",
			"tongue",
			"machine",
			"eyes",
			"eyes_busy",
			"drum",
			"door",
			"ropes",
			"rainbow",
			"grey",
			"sock",
			"drop",
			"bubble",
		}
	do
		table.insert(out, "suds/" .. name)
	end
	for n = 1, #Wash.LAMBS do
		table.insert(out, "suds/lamb" .. n)
	end
	for _, row in Wash.Crumbs do
		if not seen[row[1]] then
			seen[row[1]] = true
			table.insert(out, row[1])
		end
	end
	return out
end

return Wash
