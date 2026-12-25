-- What stands before a kitten like a tree, round as she sees it from two steps away: the same plants as in Kit/tiny and Kit/grass, at the
-- same size and in the same place. client/Grass changes one for the other close to her; from farther away nobody could tell them apart.

local INK = 0.045 -- studs of the line around them, at scale 1
local STALK, FRESH, DEEP = 0x35A84A, 0x9BEF58, 0x2FA338

-- The line around it, drawn after a coarser body: only its rim is ever seen.
local function inked(make, shape, body, line: number?): any
	return {
		make.Craft.piece(
			shape:Hull(line or INK, 0x1B1B2F, { of = body, uneven = 0.4, below = 0.4 }),
			"SmoothPlastic"
		),
	}
end

-- One petal along x from the origin: `long` studs, `wide` at its widest, its end `cup` studs higher; a furrow along its middle.
local function petal(Shape, long: number, wide: number, cup: number, from: number, to: number): any
	local out = Shape.new()
	local rows = {}
	for i, at in { { 0.08, 0.34 }, { 0.42, 0.88 }, { 0.8, 0.94 }, { 1, 0.36 } } do
		local u, half = at[1], at[2] * wide / 2
		rows[i] = {}
		for k = -1, 1 do
			local y = cup * u * u + (if k == 0 then -0.08 else 0.04) * wide
			rows[i][k] = out:Vertex(long * u * (1 - 0.05 * math.abs(k)), y, k * half)
		end
	end
	for i = 2, #rows do
		local a, b = rows[i - 1], rows[i]
		out:Quad(a[-1], a[0], b[0], b[-1], from, -1, 0)
		out:Quad(a[0], a[1], b[1], b[0], from, -1, 0)
	end
	out:Paint(function(x)
		return Shape.Colour.mix(from, to, math.clamp(x / long * 1.15 - 0.1, 0, 1))
	end)
	-- from below: she looks up at it, and the light shines through
	local through = Shape.Colour.mix(Shape.Colour.mix(from, to, 0.6), 0xFFFFFF, 0.28)
	local low = out:Vertex(long * 0.55, cup * 0.3 - 0.12 * wide, 0)
	local ring = { rows[1][-1], rows[2][-1], rows[3][-1], rows[4][0], rows[3][1], rows[2][1], rows[1][1] }
	for i, corner in ring do
		out:Triangle(low, corner, ring[i % #ring + 1], through, -1, 0)
	end
	return out:Soft(180)
end

-- A flower that looks up: petals in one or two rings around a cushion with dots.
local function flower(
	Shape,
	o: {
		petals: number,
		long: number,
		wide: number,
		cup: number,
		from: number,
		to: number,
		heart: number,
		dots: number,
	}
): (any, any)
	local out = Shape.new()
	for i = 1, o.petals do
		local much = if i % 2 == 0 then 1 else 0.92
		out:Add(
			petal(Shape, o.long * much, o.wide, o.cup, o.from, o.to):Turn(0, i * 360 / o.petals, 0),
			0,
			if i % 2 == 0 then 0 else 0.03,
			0
		)
	end
	local petals = out:Clone() -- the ink goes around each of them
	local r = o.long * 0.3
	out:Add(Shape.lathe({
		{ 0, r * 0.75 },
		{ r * 0.62, r * 0.6 },
		{ r, r * 0.12 },
		{ r * 0.7, -r * 0.3 },
		{ 0, -r * 0.4 },
	}, { sides = 10, soft = 180, colour = o.heart }))
	for i = 1, 5 do
		local a = i * 2.4
		local far = r * 0.68 * math.sqrt((i - 0.5) / 5)
		out:Add(
			Shape.ball(Vector3.new(r * 0.24, r * 0.2, r * 0.24), 0):Paint(o.dots),
			math.cos(a) * far,
			r * (0.74 - 0.4 * (far / r) ^ 2),
			math.sin(a) * far
		)
	end
	return out, petals
end

-- Each part comes twice: as it is seen, and coarse for the ink around it.
local function stalk(Shape, points: { { number } }, thick: any): (any, any)
	local thin = #points == 2
	return Shape.tube(
		points,
		thick,
		{ sides = if thin then 5 else 7, smooth = if thin then 0 else 1, colour = STALK, soft = 180 }
	),
		Shape.tube(points, thick, { sides = 4, smooth = 0, colour = STALK, soft = 180 })
end

local function blade(Shape, long: number, lean: number, turn: number): (any, any)
	local a = math.rad(turn)
	local function one(sides: number, smooth: number): any
		local shape = Shape.tube({
			{ 0, -0.4, 0 },
			{ lean * 0.12, long * 0.4, 0 },
			{ lean * 0.45, long * 0.76, 0 },
			{ lean, long, 0 },
		}, function(t)
			return 0.32 * (0.75 + 0.5 * math.sin(math.min(t * 1.6, 1) * math.pi)) * (1 - t * t * 0.96)
		end, { sides = sides, smooth = smooth, colour = FRESH, soft = 180, flat = 0.45 })
		return shape:Turn(0, turn, 0):Move(math.cos(a) * 0.35, 0, -math.sin(a) * 0.35)
	end
	return one(6, 1):Paint(function(_, y)
		return Shape.Colour.mix(DEEP, FRESH, math.clamp(y / long, 0, 1) ^ 0.7)
	end),
		one(4, 0)
end

-- A leaf of clover, a heart that is folded a little along its middle, with the pale bow that every clover has. Along x, its point at -1.3.
local function heart(Shape, size: number, sides: number): (any, any)
	local function one(profile: { { number } }, many: number): any
		local shape = Shape.lathe(profile, { sides = many, soft = 180, colour = 0x43BC58 })
		return shape
			:Warp(function(x, y, z)
				local far = math.sqrt(x * x + z * z)
				local a = math.abs(math.atan2(z, x))
				local notch = 1 - 0.3 * math.exp(-(a / 0.3) ^ 2) -- where the heart has its dent
				return x * notch, y + math.abs(z) * 0.24 - 0.1 * (far / 1.35) ^ 2, z * notch * 1.04
			end)
			:Scale(size, size, size)
	end
	local bow = if sides > 12
		then {
			{ 0, 0.05 },
			{ 0.48, 0.11 },
			{ 0.52, 0.115 },
			{ 0.8, 0.155 },
			{ 0.84, 0.16 },
			{ 1.35, 0.13 },
			{ 0, -0.1 },
		}
		else { { 0, 0.05 }, { 0.7, 0.14 }, { 1.35, 0.13 }, { 0, -0.1 } }
	local leaf = one(bow, sides)
	leaf:Paint(function(x, y, z)
		local far = math.sqrt((x / size) ^ 2 + (z / size) ^ 2)
		if y / size < 0.02 and far < 0.3 then
			return 0xB9F08E -- from below the light shines through it
		end
		return if y / size > 0.02 and far > 0.36 and far < 0.86 then 0xB4F2A4 else 0x3DB653
	end)
	return leaf, one({ { 0, 0.1 }, { 1.35, 0.13 }, { 0, -0.1 } }, math.max(8, sides // 2))
end

type Two = { out: any, body: any }
local function both(Shape): Two
	return { out = Shape.new(), body = Shape.new() }
end
local function add(it: Two, a: any, b: any, x: number?, y: number?, z: number?)
	it.out:Add(a, x or 0, y or 0, z or 0)
	it.body:Add(b, x or 0, y or 0, z or 0)
end

local function clover(leaves: number): any
	return function(make)
		local Shape = make.Shape
		local it = both(Shape)
		add(it, stalk(Shape, { { 0, -0.2, 0 }, { 0.25, 1.9, 0.1 }, { 0, 3.7, 0 } }, 0.17))
		for i = 1, leaves do
			local leaf, coarse = heart(Shape, 1, 18)
			local turn = i * 360 / leaves
			local up = 3.7 + (if i % 2 == 0 then 0.05 else 0)
			add(it, leaf:Move(1.2, 0, 0):Turn(0, turn, 0), coarse:Move(1.2, 0, 0):Turn(0, turn, 0), 0, up, 0)
		end
		return inked(make, it.out, it.body)
	end
end

-- Three flowers on their stalks, as Kit/grass has them (blossoms).
local function blossoms(colours: { number }, petals: number, size: number, heartOf: number): any
	return function(make)
		local Shape = make.Shape
		local it = both(Shape)
		add(it, blade(Shape, 2.4, 1.2, 150))
		add(it, blade(Shape, 2, 1.5, 300))
		for i, f in { { 0.1, 2.7, 0.2, 14 }, { 1.2, 1.9, -0.7, -18 }, { -0.9, 2.1, 0.9, 20 } } do
			add(
				it,
				stalk(Shape, {
					{ f[1] * 0.4, 0, f[3] * 0.4 },
					{ f[1] * 0.6, f[2] * 0.6, f[3] * 0.7 },
					{ f[1], f[2], f[3] },
				}, 0.1)
			)
			local much = size * (1.1 - 0.12 * i)
			local bloom, star = flower(Shape, {
				petals = petals,
				long = much,
				wide = much * (if petals > 6 then 0.72 else 1.02),
				cup = 0.3 * much,
				from = colours[1],
				to = colours[2],
				heart = heartOf,
				dots = 0xFFF6C8,
			})
			add(
				it,
				bloom:Turn(f[4], i * 40, f[4] * 0.6),
				star:Turn(f[4], i * 40, f[4] * 0.6),
				f[1],
				f[2] + 0.1,
				f[3]
			)
		end
		return inked(make, it.out, it.body, 0.016)
	end
end

-- The spots on the cap of a mushroom: degrees around it, degrees up, studs.
local SPOTS = {
	{ 8, 20, 0.3 },
	{ 62, 34, 0.22 },
	{ 118, 24, 0.27 },
	{ 170, 40, 0.2 },
	{ 214, 20, 0.25 },
	{ 262, 38, 0.24 },
	{ 318, 42, 0.19 },
	{ 36, 58, 0.16 },
	{ 290, 66, 0.2 },
	{ 96, 62, 0.17 },
}

return {
	["toon/near_clover"] = clover(3),
	["toon/near_luck"] = clover(4),
	["toon/near_shroom"] = function(make)
		local Shape = make.Shape
		local function foot(sides: number): any
			return Shape.lathe(
				{ { 0.36, 1.75 }, { 0.37, 1.25 }, { 0.42, 0.7 }, { 0.54, 0.15 }, { 0.62, -0.2 } },
				{ sides = sides, soft = 180, colour = 0xFFF1D8, open = true }
			)
		end
		local function hat(sides: number, profile: { { number } }): any
			return Shape.lathe(profile, { sides = sides, soft = 180, colour = 0xFF5D63, open = true })
		end
		local out = foot(14)
		out:Add( -- its little skirt
			Shape.lathe(
				{ { 0.36, 1.36 }, { 0.5, 1.2 }, { 0.62, 1.02 }, { 0.5, 1.08 }, { 0.36, 1.18 } },
				{ sides = 14, soft = 180, colour = 0xFFE3C4, open = true }
			)
		)
		local cap = hat(18, {
			{ 0, 1.36 },
			{ 0.42, 1.27 },
			{ 0.82, 1.0 },
			{ 1.1, 0.6 },
			{ 1.23, 0.24 },
			{ 1.18, 0.03 },
			{ 1.02, 0 },
		})
		cap:Paint(function(_, y)
			return Shape.Colour.mix(0xE8394E, 0xFF7A70, math.clamp(y / 1.3, 0, 1))
		end)
		-- gills: a fan of folds from the rim to the stalk
		local gills = Shape.new()
		local FOLDS = 36
		local rim, root = {}, {}
		for i = 0, FOLDS - 1 do
			local a = i / FOLDS * 2 * math.pi
			local deep = if i % 2 == 0 then 0.1 else 0
			rim[i] = gills:Vertex(math.cos(a) * 1.04, deep * 0.5, math.sin(a) * 1.04)
			root[i] = gills:Vertex(math.cos(a) * 0.34, 0.24 + deep, math.sin(a) * 0.34)
		end
		for i = 0, FOLDS - 1 do
			local k = (i + 1) % FOLDS
			gills:Quad(rim[i], root[i], root[k], rim[k], if i % 2 == 0 then 0xFFE9CF else 0xE9B894, 0, 0)
		end
		cap:Add(gills)
		for i, spot in SPOTS do
			-- on the cap, looking the way it looks there
			local a, up = math.rad(spot[1]), math.rad(spot[2])
			local away, r = math.cos(up) * 1.2, spot[3]
			cap:Add(
				Shape.lathe({ { 0, 0.07 }, { r * 0.75, 0.045 }, { r, -0.05 } }, {
					sides = 10,
					soft = 180,
					colour = if i % 3 == 0 then 0xFFF3E2 else 0xFFFFFF,
					open = true,
				})
					:Turn(0, 0, -(90 - spot[2] * 1.08))
					:Turn(0, -spot[1], 0),
				math.cos(a) * away,
				0.06 + math.sin(up) * 1.24,
				math.sin(a) * away
			)
		end
		out:Add(cap:Turn(8, 0, -6), 0, 1.45, 0)
		local body = foot(8)
		body:Add(
			hat(16, { { 0, 1.36 }, { 0.82, 1 }, { 1.23, 0.24 }, { 1.02, 0 }, { 0.3, 0.2 } }):Turn(8, 0, -6),
			0,
			1.45,
			0
		)
		return make.Craft.toon(out, { unit = 2.4, line = INK, strokes = 0, shade = 0.22, body = body })
	end,
	["toon/near_bud"] = function(make)
		local Shape = make.Shape
		local it = both(Shape)
		add(it, blade(Shape, 2.4, 1.2, 150))
		add(it, blade(Shape, 2.6, 1.3, 15))
		add(it, blade(Shape, 1.9, 1.4, 215))
		add(it, stalk(Shape, { { 0, 0, 0 }, { 0.1, 1.6, 0 }, { 0, 3.2, 0.2 } }, 0.12))
		local bloom, star = flower(Shape, {
			petals = 12,
			long = 1.02,
			wide = 0.46,
			cup = 0.16,
			from = 0xFFEBD6,
			to = 0xFFFFFF,
			heart = 0xFFC23A,
			dots = 0xE8941E,
		})
		add(it, bloom:Turn(20, 0, 0), star:Turn(20, 0, 0), 0, 3.36, 0.3)
		return inked(make, it.out, it.body, 0.014)
	end,
	["toon/near_pink"] = blossoms({ 0xFF6FB0, 0xFFB7DA }, 5, 0.95, 0xFFD76A),
	["toon/near_sun"] = blossoms({ 0xFFB21E, 0xFFE75C }, 9, 0.85, 0xB9632A),
	["toon/near_lilac"] = blossoms({ 0x7E55E8, 0xC9A4FF }, 5, 1.02, 0xFFE27A),
	-- The cushion of clover: fifteen leaves with their bows, and two blossoms like snowballs, made of florets.
	["toon/near_cushion"] = function(make)
		local Shape = make.Shape
		local it = both(Shape)
		for i, at in
			{ { 0, 0, 1.1 }, { 1.5, 0.5, 0.8 }, { -1.3, 0.8, 0.9 }, { 0.5, -1.5, 0.7 }, { -1, -1.1, 1 } }
		do
			add(it, stalk(Shape, { { at[1] * 0.7, -0.1, at[2] * 0.7 }, { at[1], at[3], at[2] } }, 0.07))
			for k = 0, 2 do
				local leaf, coarse = heart(Shape, 0.52, 10)
				local turn = k * 120 + i * 47
				add(
					it,
					leaf:Move(0.62, 0, 0):Turn(0, turn, 0),
					coarse:Move(0.62, 0, 0):Turn(0, turn, 0),
					at[1],
					at[3],
					at[2]
				)
			end
		end
		for _, at in { { 0.6, 1.7, 0.4 }, { -0.8, 1.45, -0.2 } } do
			add(it, stalk(Shape, { { at[1] * 0.6, 0, 0 }, { at[1], at[2], at[3] } }, 0.08))
			local ball = Shape.new()
			for n = 1, 16 do -- little horns all around
				local up = 1 - 1.5 * (n - 0.5) / 16
				local a, side = n * 2.4, math.sqrt(1 - up * up)
				ball:Add(
					Shape.ball(Vector3.new(0.25, 0.4, 0.25), 0)
						:Paint(if up > 0.1 then 0xFFFFFF else 0xFFC4DE)
						:Turn(0, 0, -math.deg(math.acos(up)))
						:Turn(0, -math.deg(a), 0),
					math.cos(a) * side * 0.32,
					up * 0.32,
					math.sin(a) * side * 0.32
				)
			end
			add(it, ball, Shape.ball(Vector3.new(0.78, 0.76, 0.78), 1), at[1], at[2], at[3])
		end
		return inked(make, it.out, it.body)
	end,
}
