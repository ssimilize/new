--[[
	Den: Bolster's Hollow as numbers, in the frame of shared/Hollow (+z is the way out). Pure: the floor one walks on and the floor one sees
	are the same function.

		Den.WELL                         { x, z, r, deep }: the shaft in the middle; his heart lies at its bottom and throws one out again
		Den.Sites                        the cushions of the floor: { x, z, high, colour, kind }; Den.cell(n) -> its corners { { x, z } }
		Den.height(x, z) -> y            the floor beside the shaft
		Den.wide(y) -> r                 how wide the shaft is at this height (y < 0)
		Den.over(x, z) -> boolean        nothing under her but the shaft
		Den.bottom(x, z) -> y            the heart
		Den.beat(now, quick) -> 0..1     his heart: two knocks and a rest
		Den.way(ax, az, bx, bz) -> x, z  where to walk now to get from a to b, round the shaft
		Den.Lost, Den.Crumbs, Den.Hung, Den.HOME      what lies about
]]

local WALL = 57.4
local WELL = { x = 0, z = -24, r = 16, deep = 112 }
local SEAM, SOFT = 7, 1.7

local COLOURS = {
	0xE8607F, -- rose
	0x3FA7A0, -- teal
	0xF2B33D, -- mustard
	0x8C62C4, -- plum
	0x5AA9E6, -- sky
	0x7DBB57, -- leaf
	0xF08A4B, -- apricot
	0xF7E3BD, -- cream
	0xD6496B,
	0x3C7FBF,
}

type Any = any

local Den = { WELL = WELL, WALL = WALL }

local function chance(n: number): number
	local v = math.sin(n * 12.9898 + 4.1) * 43758.5453
	return v - math.floor(v)
end

-- ─── The floor: what he has slept on for a hundred years ───────────────────────

local Sites: { Any } = {}
local holes: { Any } = {} -- partners on the other side of the rim: so the cushions end where the shaft begins

for i = 0, 9 do
	local a = (i + 0.5) / 10 * 2 * math.pi
	local far, near = 27.5, 2 * (WELL.r + 1.4) - 27.5
	table.insert(Sites, { x = WELL.x + math.cos(a) * far, z = WELL.z + math.sin(a) * far })
	table.insert(holes, { x = WELL.x + math.cos(a) * near, z = WELL.z + math.sin(a) * near })
end
for row = -4, 4 do
	for column = -4, 4 do
		local n = row * 11 + column
		local x = (column + (row % 2) / 2) * 15 + (chance(n) - 0.5) * 6
		local z = row * 13 + 3 + (chance(n + 0.5) - 0.5) * 6
		if x * x + z * z < 53 * 53 and (x - WELL.x) ^ 2 + (z - WELL.z) ^ 2 > 39 * 39 then
			table.insert(Sites, { x = x, z = z })
		end
	end
end
for n, site in Sites do
	site.high = 1.3 + 1.5 * chance(n + 40)
	site.colour = COLOURS[(n * 3 + n // 10) % #COLOURS + 1]
	site.kind = n % 4 -- 0 plain, 1 stripes, 2 squares, 3 dots
	site.turn = chance(n + 80) * math.pi
end
Den.Sites = Sites

-- Which cushion this is, and how far it is to its seam.
local function seam(x: number, z: number): (Any, number)
	local best, least = nil, math.huge
	for _, s in Sites do
		local d = (x - s.x) ^ 2 + (z - s.z) ^ 2
		if d < least then
			best, least = s, d
		end
	end
	local far = WALL - math.sqrt(x * x + z * z)
	local function against(s: Any)
		if s ~= best then
			local d = (x - s.x) ^ 2 + (z - s.z) ^ 2
			local between = math.sqrt((s.x - best.x) ^ 2 + (s.z - best.z) ^ 2)
			far = math.min(far, (d - least) / (2 * between))
		end
	end
	for _, s in Sites do
		against(s)
	end
	for _, s in holes do
		against(s)
	end
	return best, math.max(0, far)
end

function Den.height(x: number, z: number): number
	local site, far = seam(x, z)
	local y = site.high * (1 - (1 - math.min(1, far / SEAM)) ^ SOFT)
	-- The button pulls its middle down.
	y *= 1 - 0.4 * math.exp(-((x - site.x) ^ 2 + (z - site.z) ^ 2) / 3)
	local rim = math.sqrt((x - WELL.x) ^ 2 + (z - WELL.z) ^ 2) - WELL.r - 1.2
	return math.max(y, 2.3 * math.exp(-(rim / 1.7) ^ 2))
end

-- The corners of a cushion, all the way round.
function Den.cell(n: number): { { number } }
	local site = Sites[n]
	local cell: { { number } } = {}
	for i = 0, 39 do
		local a = i / 40 * 2 * math.pi
		cell[i + 1] = { math.cos(a) * WALL, math.sin(a) * WALL }
	end
	local function cut(s: Any)
		if s == site then
			return
		end
		local nx, nz = s.x - site.x, s.z - site.z
		local at = (s.x * s.x + s.z * s.z - site.x * site.x - site.z * site.z) / 2
		local out = {}
		for i, p in cell do
			local q = cell[i % #cell + 1]
			local dp, dq = p[1] * nx + p[2] * nz - at, q[1] * nx + q[2] * nz - at
			if dp <= 0 then
				table.insert(out, p)
			end
			if (dp < 0 and dq > 0) or (dp > 0 and dq < 0) then
				local t = dp / (dp - dq)
				table.insert(out, { p[1] + (q[1] - p[1]) * t, p[2] + (q[2] - p[2]) * t })
			end
		end
		cell = out
	end
	for _, s in Sites do
		cut(s)
	end
	for _, s in holes do
		cut(s)
	end
	return cell
end

-- ─── The shaft ────────────────────────────────────────

function Den.wide(y: number): number
	return WELL.r - 4.5 * math.clamp(-y / WELL.deep, 0, 1)
end

function Den.over(x: number, z: number): boolean
	return (x - WELL.x) ^ 2 + (z - WELL.z) ^ 2 < WELL.r * WELL.r
end

function Den.bottom(x: number, z: number): number
	local d = ((x - WELL.x) ^ 2 + (z - WELL.z) ^ 2) / 144
	return -WELL.deep + 5 * math.sqrt(math.max(0, 1 - d))
end

function Den.beat(now: number, quick: number?): number
	local t = now * (quick or 1) % 1.25
	local function knock(at: number, long: number): number
		local s = t - at
		return if s < 0 then 0 else math.min(1, s / 0.05) * math.exp(-math.max(0, s - 0.05) / long)
	end
	return math.min(1, knock(0, 0.11) + 0.72 * knock(0.27, 0.2))
end

function Den.way(ax: number, az: number, bx: number, bz: number): (number, number)
	local keep = WELL.r + 7
	local dx, dz = bx - ax, bz - az
	local long = math.sqrt(dx * dx + dz * dz)
	if long < 1 then
		return bx, bz
	end
	local t = math.clamp(((WELL.x - ax) * dx + (WELL.z - az) * dz) / (long * long), 0, 1)
	if (ax + dx * t - WELL.x) ^ 2 + (az + dz * t - WELL.z) ^ 2 > (keep - 0.5) ^ 2 then
		return bx, bz
	end
	-- Round it, the shorter way, a little at a time.
	local a, b = math.atan2(az - WELL.z, ax - WELL.x), math.atan2(bz - WELL.z, bx - WELL.x)
	local turn = (b - a + math.pi) % (2 * math.pi) - math.pi
	local next_ = a + math.clamp(turn, -0.5, 0.5)
	return WELL.x + math.cos(next_) * keep, WELL.z + math.sin(next_) * keep
end

-- ─── What lies about ─────────────────────────────────────

-- { recipe, x, z, turn, scale }: lost by others; there is a light in each, and the little one looks after it.
Den.Lost = {
	{ "bolster/jar", -15, 40, 20, 1.15 },
	{ "bolster/teapot", 17, 38, -150, 1.2 },
	{ "bolster/boot", -45, 4, 60, 1.35 },
	{ "bolster/clock", 45, 5, -80, 1.25 },
	{ "bolster/mitten", 28, -44, -30, 1.2 },
	{ "bolster/jar", 0, -47, 0, 1.3 },
	{ "bolster/teapot", -46, -20, 80, 1 },
}
-- Lost socks: they throw one up. In the form of Hollow.things.
Den.Throws = {
	{ x = -25, z = 13, r = 10, high = 5.4, throw = 58, turn = 205 },
	{ x = 27, z = 24, r = 10, high = 5.4, throw = 58, turn = -40 },
	{ x = -38, z = -5, r = 9, high = 5.2, throw = 66, turn = 100 },
	{ x = 40, z = -12, r = 9, high = 5.2, throw = 66, turn = 250 },
}
-- Two shy ones, on the far side of the shaft.
Den.Shy = { { x = -26, z = -39 }, { x = 25, z = -40 } }
-- Where the little one lives: a slipper somebody has been looking for since spring.
Den.HOME = { x = -39, z = 27, turn = 128, scale = 1.5 }
-- { recipe, x, z, turn, scale }: kittens are about as large as the smallest of them.
Den.Crumbs = {
	{ "bolster/biscuit", 33, 6, 30, 1.2 },
	{ "bolster/biscuit", -20, -48, 200, 0.8 },
	{ "bolster/cracker", -14, 4, 70, 1 },
	{ "bolster/cracker", 44, -27, 160, 0.9 },
	{ "bolster/popcorn", 11, 22, 0, 1 },
	{ "bolster/popcorn", 7, 28, 130, 0.75 },
	{ "bolster/popcorn", -44, -34, 60, 1.1 },
	{ "bolster/crumb", 27, 12, 0, 1 },
	{ "bolster/crumb", 25, 3, 100, 0.7 },
	{ "bolster/crumb", 39, 14, 220, 0.6 },
	{ "bolster/crumb", -10, 12, 40, 0.8 },
	{ "bolster/crumb", -19, 1, 300, 0.6 },
	{ "bolster/crumb", 12, 48, 10, 0.7 },
}
-- { recipe, angle in degrees, share of the width, y, scale }: on threads, all the way down.
Den.Hung = {
	{ "bolster/umbrella", 250, 0.62, 13, 1.1 },
	{ "bolster/jar", 20, 0.66, -9, 1 },
	{ "bolster/mitten", 150, 0.68, -16, 0.9 },
	{ "bolster/clock", 280, 0.66, -26, 1 },
	{ "bolster/boot", 75, 0.7, -37, 0.9 },
	{ "bolster/teapot", 200, 0.66, -48, 1 },
	{ "bolster/jar", 320, 0.66, -60, 1 },
	{ "bolster/umbrella", 110, 0.6, -72, 0.8 },
	{ "bolster/clock", 230, 0.62, -84, 0.9 },
	{ "bolster/jar", 10, 0.6, -95, 0.9 },
}

function Den.names(): { string }
	local out, seen = {}, {}
	local function want(name: string)
		if not seen[name] then
			seen[name] = true
			table.insert(out, name)
		end
	end
	for _, list in { Den.Lost, Den.Crumbs, Den.Hung } do
		for _, one in list do
			want(one[1])
		end
	end
	for _, name in
		{
			"shell",
			"ribs",
			"spine",
			"floor1",
			"floor2",
			"seams",
			"rim",
			"shaft",
			"scarf",
			"lights",
			"heart",
			"slipper",
			"fluff",
			"fluff_glad",
		}
	do
		want("bolster/" .. name)
	end
	return out
end

return Den
