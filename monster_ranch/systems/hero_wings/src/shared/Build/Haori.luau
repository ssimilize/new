--!native
--[[
	Haori: the open coat of a moon guard as numbers, for everything that lies on it, under it or around it (set moonpatrol: the coat
	and the trousers in hero_wear, the sash and the sheath here), and the night meadow that is printed along its hem.

		Haori.ROWS, Haori.HEM                { y, half wide, front, back } from above to below; the height of its hem
		Haori.half(y) -> studs               how far each front edge stands from the middle
		Haori.form(w, grow?) -> Field        its outer wall
		Haori.along(x, z) -> studs           along its hem from the middle of her back, to her right
		Haori.hang(w, split?) -> bind        how it hangs: the sash ties it, so all above stays with the hips (the picture on the back is
		                                     never bent); below it follows the legs, in front just so far that it lies on a lifted
		                                     thigh (as Skirt.hang). Trousers under it take the same, or they come through; split =
		                                     the height below which each half goes with its own leg alone
		Haori.meadow(w, shape, flat, { ground, grass = { s, ... }, rabbits = { { s, way, turn } } })
		                                     silver grasses and small white rabbits. flat(x, y, z, a, b, c) -> studs along the hem, studs
		                                     above it; or nil. way = "sit" "up" (looks at the moon) "hop"; turn = 1 to more s, -1 to less
		Haori.rabbit(way) -> fn(p, q)        its outline as a rule: 1 stud high, stands on q = 0, looks to +p
]]
local Tint = require(script.Parent.Tint)

local V = Vector3.new
local sqrt, abs, max, min, clamp = math.sqrt, math.abs, math.max, math.min, math.clamp

local Haori = {}

Haori.HEM = 1.2
Haori.ROWS = {
	{ 3.04, 0.33, 0.335, 0.34 },
	{ 2.95, 0.42, 0.39, 0.385 },
	{ 2.82, 0.49, 0.435, 0.415 },
	{ 2.6, 0.535, 0.47, 0.44 },
	{ 2.3, 0.57, 0.49, 0.47 },
	{ 2.0, 0.625, 0.52, 0.52 },
	{ 1.7, 0.69, 0.56, 0.585 },
	{ 1.42, 0.75, 0.605, 0.645 },
	{ Haori.HEM, 0.79, 0.635, 0.69 },
}

function Haori.half(y: number): number
	return 0.165 + 0.14 * clamp((2.95 - y) / (2.95 - Haori.HEM), -0.1, 1)
end

function Haori.form(w: any, grow: number?): any
	local rows, more = {}, grow or 0
	for i = #Haori.ROWS, 1, -1 do
		local r = Haori.ROWS[i]
		table.insert(rows, { r[1], r[2] + more, r[3] + more, r[4] + more })
	end
	return w.Field.column(rows, 0.02)
end

-- How long the hem is up to each angle, counted once.
local LENGTH, PARTS = { [0] = 0 }, 48
do
	local wide, front, back =
		Haori.ROWS[#Haori.ROWS][2], Haori.ROWS[#Haori.ROWS][3], Haori.ROWS[#Haori.ROWS][4]
	for i = 1, PARTS do
		local a = (i - 0.5) / PARTS * math.pi
		local deep = if a < math.pi / 2 then back else front
		LENGTH[i] = LENGTH[i - 1]
			+ sqrt((wide * math.cos(a)) ^ 2 + (deep * math.sin(a)) ^ 2) * math.pi / PARTS
	end
end

function Haori.along(x: number, z: number): number
	local low = Haori.ROWS[#Haori.ROWS]
	local a = math.atan2(abs(x) / low[2], z / (if z > 0 then low[4] else low[3])) / math.pi * PARTS
	local i = min(math.floor(a), PARTS - 1)
	return math.sign(x) * (LENGTH[i] + (LENGTH[i + 1] - LENGTH[i]) * (a - i))
end

local function soft(a: number, b: number, t: number): number
	t = clamp((t - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

function Haori.hang(w: any, split: number?): any
	local index = w.Figure.INDEX
	local root, waist, right, left = index.root, index.waist, index.righthip, index.lefthip
	local lap = 1.8 + 0.2
	return function(x: number, y: number, z: number, out: { number }): number
		local chest = soft(1.88, 2.36, y)
		local d = max(-z, 0.05)
		local run, sit = 1.8 + 0.342 * (y - 1.8) + 0.94 * d, 1.8 + d
		local front = 0
		if lap > y then
			front = max(
				if run > lap then (lap - y) / (run - y) else 1,
				if sit > lap + 0.06 then (lap + 0.06 - y) / (sit - y) else 1
			)
		end
		front = min(front, 0.95) * soft(0, 0.1, 1.98 - y)
		local ahead, behind = soft(0.08, 0.36, -z), soft(0.08, 0.36, z)
		local legs = ahead * front
			+ behind * 0.7 * soft(1.74, 1.2, y)
			+ (1 - ahead - behind) * 0.8 * soft(1.9, 1.45, y)
		local reach = if split then 0.32 - 0.3 * soft(split + 0.05, split - 0.12, y) else 0.32
		local side = soft(-reach, reach, x)
		out[1], out[2] = root, (1 - legs) * (1 - chest)
		out[3], out[4] = waist, (1 - legs) * chest
		out[5], out[6] = right, legs * side
		out[7], out[8] = left, legs * (1 - side)
		return 4
	end
end

-- ─── The meadow ─────────────────────────────────────────────────────────────────────

local function egg(p: number, q: number, x: number, y: number, a: number, b: number, turn: number?): number
	local c, s = math.cos(turn or 0), math.sin(turn or 0)
	local u, v = (p - x) * c + (q - y) * s, (q - y) * c - (p - x) * s
	return (1 - sqrt((u / a) ^ 2 + (v / b) ^ 2)) * min(a, b)
end

local WAYS: { [string]: { { number } } } = {
	-- body, haunch, head, two ears, tail, foot
	sit = {
		{ -0.02, 0.3, 0.33, 0.28, 0.25 },
		{ -0.12, 0.22, 0.24, 0.22 },
		{ 0.26, 0.56, 0.21, 0.185 },
		{ 0.13, 0.84, 0.075, 0.2, 0.25 },
		{ 0.27, 0.86, 0.07, 0.19, -0.05 },
		{ -0.37, 0.2, 0.1, 0.1 },
		{ 0.18, 0.055, 0.2, 0.06 },
	},
	up = {
		{ -0.02, 0.33, 0.25, 0.33, -0.1 },
		{ -0.1, 0.2, 0.26, 0.2 },
		{ 0.1, 0.74, 0.21, 0.175, 0.5 },
		{ -0.17, 0.78, 0.2, 0.07, 0.35 },
		{ -0.15, 0.88, 0.19, 0.065, 0 },
		{ -0.36, 0.14, 0.095, 0.095 },
		{ 0.14, 0.05, 0.2, 0.055 },
	},
	hop = {
		{ -0.02, 0.42, 0.36, 0.22, 0.3 },
		{ -0.22, 0.33, 0.2, 0.2 },
		{ 0.36, 0.63, 0.19, 0.17 },
		{ 0.14, 0.8, 0.2, 0.065, -0.35 },
		{ 0.2, 0.87, 0.18, 0.065, -0.7 },
		{ -0.42, 0.4, 0.09, 0.09 },
		{ -0.36, 0.13, 0.2, 0.06, 0.6 },
	},
}
local EYES = { sit = { 0.31, 0.6 }, up = { 0.13, 0.8 }, hop = { 0.41, 0.67 } }

function Haori.rabbit(way: string): (number, number) -> number
	local parts = WAYS[way]
	return function(p, q)
		if abs(p) > 0.9 or q < -0.3 or q > 1.4 then
			return -0.3
		end
		local best = -0.3
		for _, o in parts do
			best = max(best, egg(p, q, o[1], o[2], o[3], o[4], o[5]))
		end
		return best
	end
end

function Haori.meadow(w: any, shape: any, flat: any, o: any)
	local Cut, mix, c = w.Cut, w.Colour.mix, w.colours
	local silver = Tint.seen(c.metal, o.ground, 0.24)
	local white = mix(c.metal, 0xFFFFFF, 0.86)
	local size = o.size or 0.21
	-- Blades in groups: { from the middle, lean, high, 1 = with a plume that bows over }.
	local GROUPS = {
		{ { -0.05, -0.05, 0.13 }, { 0, -0.01, 0.22, 1 }, { 0.035, 0.05, 0.15 }, { 0.07, 0.07, 0.1 } },
		{ { -0.04, -0.06, 0.15 }, { 0.01, 0.03, 0.18 }, { 0.05, 0.08, 0.12 } },
		{
			{ -0.07, -0.07, 0.1 },
			{ -0.03, -0.05, 0.17 },
			{ 0.01, 0.03, 0.24, 1 },
			{ 0.05, 0.05, 0.16 },
			{ 0.09, 0.08, 0.11 },
		},
		{ { -0.03, -0.03, 0.19, 1 }, { 0.02, 0.02, 0.13 }, { 0.06, 0.07, 0.16 } },
	}
	local blades = {}
	-- From afar few and thick ones: many thin ones are only a grey haze there.
	local thick = if w.far then 1.7 else 1
	for i, s in o.grass do
		for n, one in GROUPS[(i - 1) % #GROUPS + 1] do
			if w.far and n % 2 == 1 then
				continue
			end
			local a, lean, high = s + one[1], one[2], one[3] * (o.tall or 1)
			if one[4] then
				local bow = if i % 2 == 0 then 1 else -1
				table.insert(blades, {
					{
						V(a, -0.02, 0),
						V(a + lean * 0.3, high * 0.55, 0),
						V(a + lean + 0.015 * bow, high * 0.9, 0),
						V(a + lean + 0.05 * bow, high, 0),
						V(a + lean + 0.1 * bow, high * 0.93, 0),
					},
					{ 0.008 * thick, 0.008 * thick, 0.013, 0.019, 0.004 },
				})
			else
				table.insert(blades, {
					{ V(a, -0.02, 0), V(a + lean * 0.35, high * 0.55, 0), V(a + lean, high, 0) },
					{ 0.011 * thick, 0.0095 * thick, 0.002 },
				})
			end
		end
	end
	local grass = Cut.strokes(blades)
	Cut.split(shape, function(x, y, z, a, b, k)
		local s, h = flat(x, y, z, a, b, k)
		return if s and h < 0.35 and h > -0.1 then grass(s, h, 0) else -0.3
	end, silver)
	for _, one in o.rabbits or {} do
		local s0, turn, own = one[1], one[3] or 1, (one[4] or 1) * size
		local out, eye = Haori.rabbit(one[2]), EYES[one[2]]
		local up = if one[2] == "hop" then 0.03 else 0.012
		local function place(rule: any): any
			return function(x, y, z, a, b, k)
				local s, h = flat(x, y, z, a, b, k)
				if not s or abs(s - s0) > 0.4 or h > 0.4 or h < -0.1 then
					return -0.3
				end
				return rule((s - s0) * turn / own, (h - up) / own) * own
			end
		end
		if not w.far then
			Cut.split(
				shape,
				place(function(p, q)
					return out(p, q) + 0.013 / own
				end),
				w.ink
			)
		end
		Cut.split(shape, place(out), white)
		if not w.far then
			Cut.split(
				shape,
				place(function(p, q)
					return 0.036 - sqrt((p - eye[1]) ^ 2 + (q - eye[2]) ^ 2)
				end),
				w.ink
			)
		end
	end
end

return Haori
