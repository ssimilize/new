--!native
--!optimize 2
--[[
	Weather: the signs of the ten great weathers (content/Coats) as small solid things: on the pin of a scarf, on the crown of all
	weathers. Every sign has its own outline, so that one knows it when it is ten pixels large and grey.

		Weather.put(w, id, size, put = fn(shape, finish, line, part))      each part of the sign around the origin, looking to -Z and
		                 +Z, `size` = half its height; part = 1, 2 ...
		Weather.star(points, r, thin, turn?) -> outline      for Small.slab
		Weather.flat(w, outline, rim, face, thick) -> shape      the same as a thin pillow of very few triangles: what floats about
		Weather.LIST      the ten, in the order of the year
		Weather.COLOUR[id] = { cloth, light }
]]
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)

local rad, sin, cos, abs, pi = math.rad, math.sin, math.cos, math.abs, math.pi

type Any = any

local Weather = {}

Weather.LIST =
	{ "thunder", "rainbow", "golden", "candy", "aurora", "frost", "shadow", "comet", "ember", "prism" }
Weather.COLOUR = {
	thunder = { 0xFFE14D, 0xA8F1FF },
	frost = { 0xBFEBFF, 0xFFFFFF },
	rainbow = { 0xFF7BC8, 0x7BE8FF },
	golden = { 0xFFC93C, 0xFFF3B0 },
	shadow = { 0x2B2340, 0xB36BFF },
	candy = { 0xFF9FD0, 0xA8FFDC },
	comet = { 0x3D5BFF, 0xFFB347 },
	aurora = { 0x4FE8B5, 0xB18CFF },
	ember = { 0xE8452C, 0xFFB84D },
	prism = { 0xE9F4FF, 0xFF9DF0 },
}
Weather.RAINBOW = { 0xFF6B7A, 0xFFA84D, 0xFFE45C, 0x6FE08A, 0x5CC8FF, 0x8E7BFF }

function Weather.star(points: number, r: number, thin: number, turn: number?): Any
	local out = {}
	for i = 0, points * 2 - 1 do
		local a = pi * i / points + rad(turn or 0)
		local far = if i % 2 == 0 then r else r * thin
		out[i + 1] = { sin(a) * far, cos(a) * far, true }
	end
	return out
end

function Weather.flat(w: Any, outline: Any, rim: number, face: number, thick: number?): Any
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	local many, half = #outline, (thick or 0.05) / 2
	for _, p in outline do
		shape:Vertex(p[1], p[2], 0)
	end
	local front, back = shape:Vertex(0, 0, -half), shape:Vertex(0, 0, half)
	for i = 1, many do
		local j = i % many + 1
		shape:Triangle(i, j, front, if i % 2 == 0 then rim else face, -1, owner)
		shape:Triangle(j, i, back, if i % 2 == 0 then rim else face, -1, owner)
	end
	shape:Touch()
	return shape:Outward() or shape
end

local function round(r: number, sides: number, middle: number?): Any
	local out = {}
	for i = 0, sides - 1 do
		local a = 2 * pi * i / sides
		out[i + 1] = { sin(a) * r, cos(a) * r + (middle or 0) }
	end
	return out
end
local function scaled(points: Any, s: number): Any
	local out = {}
	for i, p in points do
		out[i] = { p[1] * s, p[2] * s, p[3] }
	end
	return out
end

local BOLT = {
	{ 0.28, 1 },
	{ -0.5, -0.12 },
	{ -0.06, -0.12 },
	{ -0.36, -1 },
	{ 0.56, 0.24 },
	{ 0.08, 0.24 },
	{ 0.5, 1 },
}
local FLAME = {
	{ 0.05, 1.05, true },
	{ -0.28, 0.42 },
	{ -0.42, 0.62, true },
	{ -0.62, -0.1 },
	{ -0.52, -0.62 },
	{ 0, -0.88 },
	{ 0.52, -0.62 },
	{ 0.62, -0.06 },
	{ 0.44, 0.34, true },
	{ 0.26, 0.24 },
}

function Weather.put(w: Any, id: string, size: number, put: (Any, string, any, number) -> ())
	local far, mix = w.far, w.Colour.mix
	local a, b = Weather.COLOUR[id][1], Weather.COLOUR[id][2]
	local T, L = size * 0.42, 0.024
	local function slab(points: Any, o: Any): Any
		local full = {
			thick = o.thick or T,
			rim = o.rim or 0.2,
			side = o.side,
			border = o.border,
			face = o.face,
			middle = o.middle,
		}
		return Small.slab(w, points, full)
	end
	if id == "thunder" then
		put(
			slab(scaled(BOLT, size), { side = 0xE0A81E, border = 0xFFF6B8, face = a, rim = 0.16 }),
			"matt",
			L,
			1
		)
	elseif id == "frost" then
		-- Six arms, each with two barbs.
		local out = {}
		for i = 0, 5 do
			local at = rad(i * 60)
			for _, p in
				if far
					then { { 0, 1 }, { 30, 0.4 } }
					else {
						{ -9, 1 },
						{ 9, 1 },
						{ 12, 0.72 },
						{ 25, 0.8 },
						{ 26, 0.5 },
						{ 34, 0.5 },
						{ 35, 0.8 },
						{ 48, 0.72 },
					}
			do
				local t = at + rad(p[1])
				table.insert(out, { sin(t) * p[2] * size, cos(t) * p[2] * size })
			end
		end
		put(slab(out, { side = 0x8CC6F2, border = 0xFFFFFF, face = a, rim = 0.3 }), "matt", L, 1)
	elseif id == "rainbow" then
		-- Half a ring in five colours, a cloud at each foot.
		local steps, bands = if far then 5 else 8, if far then 2 else 4
		local shape = w.Shape.new()
		local owner = shape:Part("ball")
		local ids = {}
		for i = 0, steps do
			local t = pi * i / steps
			ids[i] = {}
			for n = 0, bands do
				local r = size * (0.98 - 0.56 * n / bands)
				ids[i][n] = {
					shape:Vertex(-cos(t) * r, sin(t) * r - size * 0.42, -T / 2),
					shape:Vertex(-cos(t) * r, sin(t) * r - size * 0.42, T / 2),
				}
			end
		end
		for i = 1, steps do
			local p, q = ids[i - 1], ids[i]
			for n = 1, bands do
				local colour = Weather.RAINBOW[if far then n * 3 - 2 else n]
				shape:Quad(p[n - 1][1], q[n - 1][1], q[n][1], p[n][1], colour, -1, owner)
				shape:Quad(p[n - 1][2], p[n][2], q[n][2], q[n - 1][2], colour, -1, owner)
			end
			shape:Quad(p[0][1], p[0][2], q[0][2], q[0][1], Weather.RAINBOW[1], -1, owner)
			shape:Quad(p[bands][1], q[bands][1], q[bands][2], p[bands][2], Weather.RAINBOW[4], -1, owner)
		end
		for _, i in { 0, steps } do
			for n = 1, bands do
				local p, q = ids[i][n - 1], ids[i][n]
				if i == 0 then
					shape:Quad(p[1], q[1], q[2], p[2], 0xFFFFFF, -1, owner)
				else
					shape:Quad(p[1], p[2], q[2], q[1], 0xFFFFFF, -1, owner)
				end
			end
		end
		shape:Touch()
		put(shape:Outward() or shape, "matt", L, 1)
		if not far then
			for side = -1, 1, 2 do
				local cloud = w.Shape.new()
				for _, one in { { 0, 0, 0.3 }, { 0.26, -0.06, 0.2 }, { -0.26, -0.06, 0.2 } } do
					cloud:Add(
						Small.bead(w, one[3] * size, 0xFFFFFF, { sides = 6, rows = 3 }),
						CFrame.new((side * 0.7 + one[1]) * size, (one[2] - 0.46) * size, 0)
					)
				end
				put(cloud, "matt", L, 2)
			end
		end
	elseif id == "golden" then
		put(
			slab(
				Weather.star(if far then 6 else 9, size, 0.68),
				{ side = 0xE08A1E, border = 0xFFA62E, face = b, rim = 0.42 }
			),
			"matt",
			L,
			1
		)
	elseif id == "shadow" then
		-- The eclipse: a black disc before a wreath of light.
		put(
			slab(
				Weather.star(if far then 6 else 11, size, 0.8),
				{ thick = T * 0.6, side = b, border = 0xE9CCFF, face = b, rim = 0.3 }
			),
			"matt",
			L,
			1
		)
		put(
			slab(
				round(size * 0.66, if far then 7 else 13),
				{ thick = T * 1.3, side = a, border = mix(a, b, 0.35), face = a, rim = 0.16 }
			),
			"matt",
			false,
			2
		)
	elseif id == "candy" then
		local puff = {}
		local many = if far then 6 else 14
		for i = 0, many - 1 do
			local t = 2 * pi * i / many
			local r = size * (0.62 + (if far then 0 else 0.11 * abs(sin(t * 3.5))))
			puff[i + 1] = { sin(t) * r, cos(t) * r + size * 0.32 }
		end
		put(
			slab(puff, {
				thick = T * 1.4,
				side = 0xE86CB0,
				border = 0xFFC6E4,
				face = a,
				rim = 0.3,
				middle = { 0, size * 0.32 },
			}),
			"matt",
			L,
			1
		)
		local s = size
		put(
			slab({
				{ -0.1 * s, -0.36 * s },
				{ 0.1 * s, -0.36 * s },
				{ 0.03 * s, -1 * s },
				{ -0.03 * s, -1 * s },
			}, {
				thick = 0.14 * s,
				side = b,
				border = b,
				face = 0xFFFFFF,
			}),
			"matt",
			L,
			2
		)
	elseif id == "comet" then
		-- It falls to the lower right; three tails behind it.
		local s = size
		put(
			slab(
				scaled({
					{ -0.98, 0.98 },
					{ -0.3, 0.62 },
					{ -0.42, 0.98 },
					{ 0.42, 0.24 },
					{ 0.72, -0.28 },
					{ 0.52, -0.72 },
					{ 0.04, -0.82 },
					{ -0.36, -0.56 },
					{ -0.98, 0.3 },
					{ -0.62, 0.26 },
				}, s),
				{ side = 0x2438B8, border = 0x8FB4FF, face = a, rim = 0.18, middle = { 0.12 * s, -0.2 * s } }
			),
			"matt",
			L,
			1
		)
		local head = w.Shape.new():Add(
			slab(
				Weather.star(5, 0.46 * s, 0.56, 20),
				{ thick = T * 1.4, side = 0xF08A2A, border = b, face = 0xFFF1C0, rim = 0.35 }
			),
			CFrame.new(0.2 * s, -0.3 * s, 0)
		)
		put(head, "matt", false, 2)
	elseif id == "aurora" then
		-- A curtain in three waves, green below, violet above.
		local shape = w.Shape.new()
		local owner = shape:Part("ball")
		local steps, up = if far then 4 else 9, { -0.86, -0.4, 0.25, 0.95 }
		local tones = { 0xC9FFE6, a, b }
		local sheets = {}
		for k, off in { -T * 0.16, T * 0.16 } do
			sheets[k] = {}
			for i = 0, steps do
				local u = i / steps
				sheets[k][i] = {}
				for n, y in up do
					local lift = 0.13 * sin(u * 9 + 1) + (if n == 4 then 0.12 * sin(u * 21) else 0)
					sheets[k][i][n] = shape:Vertex(
						(u * 1.8 - 0.9) * size,
						(y * (0.82 + 0.18 * sin(u * pi)) + lift) * size,
						off + 0.2 * size * sin(u * 11)
					)
				end
			end
		end
		for i = 1, steps do
			for n = 1, 3 do
				local f, g = sheets[1], sheets[2]
				shape:Quad(f[i - 1][n], f[i][n], f[i][n + 1], f[i - 1][n + 1], tones[n], -1, owner)
				shape:Quad(g[i - 1][n], g[i - 1][n + 1], g[i][n + 1], g[i][n], tones[n], -1, owner)
			end
			for _, n in { 1, 4 } do
				local p, q = sheets[1], sheets[2]
				local tone = if n == 1 then 0xFFFFFF else b
				if n == 1 then
					shape:Quad(p[i - 1][n], q[i - 1][n], q[i][n], p[i][n], tone, -1, owner)
				else
					shape:Quad(p[i - 1][n], p[i][n], q[i][n], q[i - 1][n], tone, -1, owner)
				end
			end
		end
		shape:Touch()
		put(shape:Outward() or shape, "matt", L, 1)
	elseif id == "ember" then
		put(
			slab(
				Small.smooth(scaled(FLAME, size), if far then 1 else 2),
				{ side = 0xB82A1C, border = a, face = b, rim = 0.4, middle = { 0, -0.3 * size } }
			),
			"matt",
			L,
			1
		)
	elseif id == "prism" then
		local s = size
		put(
			slab({ { 0, 0.95 * s }, { 0.9 * s, -0.66 * s }, { -0.9 * s, -0.66 * s } }, {
				thick = T * 1.3,
				side = 0xBFD8FF,
				border = 0xFFFFFF,
				face = 0xDCEBFF,
				rim = 0.24,
			}),
			"matt",
			L,
			1
		)
		if not far then
			-- The light goes in white and comes out in colours.
			for i = 1, 4 do
				local y = 0.12 - i * 0.17
				local band = slab(
					{ { 0.02 * s, -0.04 * s }, { 1.18 * s, (y + 0.1) * s }, { 1.18 * s, (y - 0.07) * s } },
					{
						thick = T * 1.5,
						side = Weather.RAINBOW[i],
						border = Weather.RAINBOW[i],
						face = Weather.RAINBOW[i],
						rim = 0.1,
						middle = { 0.8 * s, (y * 0.68) * s },
					}
				)
				put(band, "matt", false, 2)
			end
		end
	end
end

return Weather
