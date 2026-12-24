--!native
--[[
	It Runs a Bit: the skirt of the painted coat, blue, with coral that comes from above; along its hem it drips. Under it trousers of
	which only the upper half is done: below they are plain linen with pencil lines and a figure in every field, painting by numbers.
	Two fields of the skirt are not done either, one in front and one behind. Page: design/hero/lands/painted.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Paint = require(Build.Paint)
local Skirt = require(Build.Skirt)
local Tights = require(Build.Tights)
local Wet = require(Build.Wet)
local V = Vector3.new
local rad, sin, cos, atan2, abs = math.rad, math.sin, math.cos, math.atan2, math.abs

local ROWS = {
	{ 2.04, 0.5, 0.45, 0.46 },
	{ 1.86, 0.54, 0.52, 0.54 },
	{ 1.6, 0.575, 0.61, 0.64 },
	{ 1.36, 0.6, 0.68, 0.72 },
	{ 1.16, 0.61, 0.72, 0.78 },
}
local FOLDS, DEEP = 6, 0.075
-- How much lower or higher the hem is there: it has run unevenly.
local function lift(degrees: number): number
	return 0.03 * sin(rad(degrees * 3 + 40)) + 0.025 * sin(rad(degrees * 7)) - 0.05 * cos(rad(degrees))
end

return {
	id = "runsabit",
	slot = "bottom",
	name = "It Runs a Bit",
	set = "nearlydone",
	tier = 4,
	channels = { "main", "accent", "glow" },
	make = function(w)
		local c = w.colours
		local far = w.far

		-- ── The trousers: from her hips to the knee he was still at work ──
		local X = 0.3
		local lines: { any } = {
			-- the seam at the side, drawn twice; the crease; a cross where the knee is
			{ { 0.3, 0.1 }, { 0.32, 0.6 }, { 0.31, 1.4 } },
			{ { -0.36, 0.12 }, { -0.35, 0.7 }, { -0.37, 1.35 } },
			-- fields that go round the leg, and what goes into them
			{ { -0.8, 0.8 }, { -0.4, 0.72 }, { -0.1, 0.84 }, { 0.25, 0.74 }, { 0.8, 0.8 } },
			{ { -0.8, 0.3 }, { -0.1, 0.24 }, { 0.3, 0.3 }, { 0.8, 0.25 } },
		}
		for _, one in
			{
				{ 4, -0.09, 0.5, 0.17 },
				{ 3, -0.05, 0.88, 0.12 },
				{ 7, 0.42, 0.5, 0.17 },
				{ 2, -0.56, 0.5, 0.17 },
				{ 3, 0.6, 0.86, 0.12 },
			}
		do
			for _, line in Paint.number(one[1], one[2], one[3], one[4]) do
				table.insert(lines, line)
			end
		end
		local function uv(x: number, y: number, z: number): (number, number)
			return atan2(abs(x) - X, -z) * 0.27, y
		end
		local paper = Paint.linen(w, {
			uv = uv,
			lines = lines,
			hatch = function(x: number, _: number, z: number): number
				return 0.08 - (abs(x) - X) + 0.35 * z - 0.12
			end,
		})
		local laid = Paint.cloth(w, {
			wide = 0.18,
			long = 0.46,
			seed = 8,
			uv = uv,
			colour = function(u: number, v: number): number?
				-- Done above.
				if v > 1.0 + 0.12 * math.noise(u * 4, 3, 3) then
					return c.main
				end
				return nil
			end,
		})
		-- Under a skirt it is dark. A painter says that with one row of lines, laid aslant with the brush for the outlines.
		local dark, STEP = w.Colour.mix(Paint.tone(c.main), w.ink, 0.9), if far then 0.2 else 0.115
		local function shade(x: number, y: number, z: number): boolean
			if y < 0.98 then
				return false
			end
			local u = atan2(abs(x) - X, -z) * 0.27
			local d = (y + u * 0.32 + 0.012 * math.noise(u * 6, y * 4, 1)) / STEP
			local k = math.floor(d)
			-- (Each begins and ends somewhere else.)
			return y > 1.02 + 0.09 * (k * 0.618 % 1) and d - k < (if far then 0.4 else 0.27)
		end
		Tights.put(w, {
			colour = c.glow,
			paint = function(shape: any)
				Paint.on(w, shape, function(x, y, z, a, b, d, old)
					if shade(x, y, z) then
						return dark
					end
					return laid(x, y, z, a, b, d, paper(x, y, z, a, b, d, old))
				end)
			end,
		})

		-- ── The skirt of the coat ──
		local skirt, form = Skirt.make(w, {
			rows = ROWS,
			sides = if far then 14 else 36,
			folds = { FOLDS, DEEP },
			lift = function(degrees: number, i: number): number
				return lift(degrees) * ((i - 1) / 4) ^ 1.6
			end,
			inside = c.glow,
			colour = c.main,
			thick = 0.04,
		})
		local function on(degrees: number, y: number): { number }
			local i = 2
			while i < #ROWS and ROWS[i][1] > y do
				i += 1
			end
			local p, q = ROWS[i - 1], ROWS[i]
			local t = math.clamp((p[1] - y) / (p[1] - q[1]), 0, 1)
			local k = if cos(rad(degrees)) > 0 then 3 else 4
			local wide, deep = p[2] + (q[2] - p[2]) * t, p[k] + (q[k] - p[k]) * t
			local r = 1 / math.sqrt((sin(rad(degrees)) / wide) ^ 2 + (cos(rad(degrees)) / deep) ^ 2)
			return { sin(rad(degrees)) * r, y, -cos(rad(degrees)) * r }
		end
		local rows = {}
		for i, one in
			{
				{ -22, 1.52, 0.075 },
				{ 20, 1.7, 0.058 },
				{ 62, 1.44, 0.08 },
				{ 112, 1.66, 0.062 },
				{ 150, 1.4, 0.084 },
				{ 190, 1.62, 0.064 },
				{ 226, 1.48, 0.08 },
				{ 280, 1.6, 0.066 },
				{ 322, 1.72, 0.056 },
			}
		do
			rows[i] = {
				{ on(one[1], 2.06), on(one[1] + 3, (2.06 + one[2]) / 2), on(one[1], one[2]) },
				{ 0.1, 0.055, 0.058, one[3] },
			}
		end
		local coral, light = Wet.run(w, form, rows)
		local over = Paint.wet(
			w,
			Paint.cloth(w, {
				wide = 0.21,
				long = 0.54,
				seed = 4,
				uv = function(x: number, y: number, z: number): (number, number)
					return atan2(x, -z) * 0.66, y
				end,
				colour = function(u: number, v: number): number
					return if v > 1.98 + 0.1 * math.noise(u * 2, 1, 1)
						then Paint.mix(w, c.accent, c.main, 0.55)
						else c.main
				end,
			}),
			{ { coral, light, c.accent } }
		)
		-- (Whoever flies behind her sees it from below: strokes there too, or it is a bare cream dome.)
		local lining = Paint.cloth(w, {
			wide = 0.2,
			long = 0.5,
			seed = 21,
			uv = function(x: number, y: number, z: number): (number, number)
				return atan2(x, -z) * 0.6, y
			end,
			colour = function(u: number, v: number): number
				return if v + 0.2 * math.noise(u * 3, 2, 5) > 1.55
					then Paint.mix(w, c.accent, c.main, 0.5)
					else Paint.mix(w, c.accent, c.glow, 0.25)
			end,
		})
		-- The fields nobody has painted yet: { from, to (degrees), low, high }
		local function field(x: number, y: number, z: number): boolean
			local a = math.deg(atan2(x, -z))
			local rag = 4 * sin(y * 23) + 3 * sin(y * 51)
			local front = a > -62 + rag and a < -16 + rag * 0.6
			local rear = a > 108 + rag and a < 158 + rag * 0.6
			return (front or rear) and y < 1.86 + 0.03 * sin(a * 0.3) and y > 1.3 + 0.03 * sin(a * 0.4 + 1)
		end
		local figures: { any } = {}
		for _, one in { { 5, -39, 1.46 }, { 8, 133, 1.46 } } do
			local u = rad(one[2]) * 0.66
			for _, line in Paint.number(one[1], u - 0.07, one[3], 0.26) do
				table.insert(figures, line)
			end
		end
		for _, edges in { { -60, -18 }, { 110, 156 } } do
			local a, b = rad(edges[1]) * 0.66, rad(edges[2]) * 0.66
			table.insert(figures, { { a, 1.38 }, { (a + b) / 2, 1.34 }, { b, 1.39 } })
			table.insert(figures, { { a + 0.03, 1.3 }, { a + 0.05, 1.86 } })
		end
		local undone = Paint.linen(w, {
			uv = function(x: number, y: number, z: number): (number, number)
				return atan2(x, -z) * 0.66, y
			end,
			lines = figures,
		})
		-- In the bottom of each fold one long line, set down at the hem and lifted on the way up.
		local function fold(x: number, y: number, z: number): boolean
			local turn = atan2(x, -z) * FOLDS / (2 * math.pi) + 0.5 + 0.05 * math.noise(y * 3, x * 2, 7)
			local k = math.floor(turn)
			local high = 1.68 + 0.24 * (k * 0.618 % 1)
			local off = abs(turn - k - 0.5) * 2 * math.pi / FOLDS * 0.7
			return off < (if far then 0.055 else 0.043) * math.clamp((high - y) / 0.4, 0, 1) ^ 0.6
		end
		Paint.on(w, skirt, function(x, y, z, a, b, d, old)
			if Skirt.inside(x, z, a, d) then
				return lining(x, y, z, a, b, d, old)
			elseif not far and field(x, y, z) and coral(x, y, z) < 0 then
				return undone(x, y, z, a, b, d, old)
			elseif fold(x, y, z) then
				return dark
			end
			return over(x, y, z, a, b, d, old)
		end)
		local hang = Skirt.hang(w, nil, 0.3)
		w:Put(skirt, {
			name = "skirt",
			bind = hang,
			line = 0.034,
			thin = false,
			far = true,
			finish = "satin",
			tones = { tint = Paint.tone },
		})

		-- ── What drips from it ──
		if far then
			return
		end
		for i, degrees in { -48, -8, 34, 70, 118, 156, 184, 214, 252, 296 } do
			local p = on(degrees, 1.17)
			local out = 1 + DEEP * cos(rad(degrees * FOLDS))
			local at = V(p[1] * out * 0.985, 1.175 + lift(degrees), p[3] * out * 0.985)
			local r = 0.042 + 0.018 * (i * 0.618 % 1)
			w:Put(Paint.drop(w, at, 0.14 + 0.16 * (i * 0.382 % 1), r, c.main), {
				name = "drip",
				bind = hang,
				line = 0.024,
				thin = false,
				tones = false,
			})
		end
	end,
}
