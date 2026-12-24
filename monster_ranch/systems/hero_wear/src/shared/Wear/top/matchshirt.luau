--!native
--[[
	Match Shirt: a loose white shirt of thin cloth with sky blue sides and one broad tangerine stripe that climbs across the chest and
	goes on round her back. There it meets a round tangerine field with a white star: the place for a number she has yet to earn.
	Measures: design/hero/anime/setpoint.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Court = require(Build.Court)
local Lay = require(Build.Lay)
local Skirt = require(Build.Skirt)
local Sleeve = require(Build.Sleeve)
local Torso = require(Build.Torso)
local V = Vector3.new

local INK = 0.034
local abs, max, min, sqrt = math.abs, math.max, math.min, math.sqrt
local LOW = -0.42
-- In the space of the arm, from below to above: wide and open, a round top in the shoulder.
local SLEEVE = {
	{ LOW + 0.13, 0.2, 0.22, 0.215, 0.025 },
	{ LOW - 0.004, 0.268, 0.297, 0.29, 0.03 },
	{ LOW, 0.29, 0.318, 0.31, 0.03 },
	{ LOW + 0.1, 0.284, 0.31, 0.302, 0.027 },
	{ -0.2, 0.264, 0.288, 0.28, 0.016 },
	{ -0.08, 0.24, 0.264, 0.258, 0.005 },
	{ 0.02, 0.21, 0.234, 0.23 },
	{ 0.1, 0.16, 0.18, 0.18 },
	{ 0.165, 0.06, 0.07, 0.07 },
}
-- From above to below: loose over the band of the jacket, then drawn in by it, then free again.
local SHIRT = {
	{ 3.05, 0.31, 0.28, 0.295 },
	{ 2.98, 0.39, 0.325, 0.34 },
	{ 2.88, 0.46, 0.385, 0.375 },
	{ 2.72, 0.51, 0.445, 0.41 },
	{ 2.5, 0.53, 0.485, 0.43 },
	{ 2.28, 0.545, 0.505, 0.455 },
	{ 2.12, 0.55, 0.5, 0.465 },
	{ 2.03, 0.525, 0.465, 0.445 },
	{ 1.95, 0.51, 0.435, 0.435 },
	{ 1.86, 0.54, 0.46, 0.468 },
	{ 1.75, 0.585, 0.497, 0.512 },
}

return {
	id = "matchshirt",
	slot = "top",
	name = "Match Shirt",
	set = "setpoint",
	tier = 3,
	channels = { "second", "main", "accent" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c, few = w.colours, w.far
		local white, sky, orange = c.second, c.main, c.accent
		local function outer(rule: any): any
			return function(x, y, z, a, _, k)
				return if Skirt.inside(x, z, a, k) then -0.3 else rule(x, y, z)
			end
		end
		-- Above it goes with her trunk, below as the jacket and the shorts do.
		local bind = w.Bind.mix(Torso.bind(w), Court.hang(w), function(_, y)
			return 1 - w.Bind.soft(1.9, 2.08, y)
		end)

		local shirt = Skirt.make(w, {
			rows = SHIRT,
			sides = if few then 14 else 28,
			inner = if few then { 9, 11 } else { 8, 9, 10, 11 },
			colour = white,
			inside = Lay.tone(Lay.tone(white)),
			thick = 0.03,
			lift = function(degrees, i)
				-- Longer behind, and the hem waves a little.
				local a = math.rad(degrees)
				return if i == 11 then -0.04 * (1 - math.cos(a)) + 0.012 * math.cos(a * 6) else 0
			end,
			wave = nil,
		})
		-- ── The sides: a wedge from the armpit to the hem ──
		local function side(x: number, y: number, z: number): number
			return if abs(x) < 0.2 then -0.3 else min(0.115 + 0.09 * (2.72 - y) - abs(z - 0.01), 2.9 - y)
		end
		Lay.on(w, shirt, outer(side), sky, 0.02)
		-- ── The stripe, climbing to her left by ten degrees, all the way round ──
		local function stripe(x: number, y: number, _: number): number
			return 0.12 - abs(y - 2.42 + 0.176 * x) * 0.985
		end
		Lay.on(w, shirt, outer(stripe), orange, 0.02)
		-- ── The field on her back ──
		local star = Court.star(0.215)
		local function field(r: number): any
			return outer(function(x, y, z)
				return if z < 0.1 then -0.3 else r - sqrt(x * x + (y - 2.49) ^ 2)
			end)
		end
		Cut.split(shirt, field(0.345), white)
		Lay.on(w, shirt, field(0.295), orange, 0.02)
		Lay.on(
			w,
			shirt,
			outer(function(x, y, z)
				return if z < 0.1 then -0.3 else star(-x, y - 2.48)
			end),
			white,
			0.02
		)
		Sleeve.line(w, shirt, SLEEVE)
		-- ── Long soft folds from the armpits, and where the jacket draws it in ──
		local folds = Cut.strokes({
			{ { V(0.43, 2.66, 0), V(0.33, 2.5, 0), V(0.27, 2.3, 0) }, { 0.013, 0.009, 0.002 }, true },
			{ { V(-0.43, 2.66, 0), V(-0.32, 2.52, 0), V(-0.24, 2.36, 0) }, { 0.013, 0.009, 0.002 }, true },
			{ { V(-0.4, 2.24, 0), V(-0.34, 2.12, 0), V(-0.31, 2.02, 0) }, { 0.002, 0.008, 0.011 }, true },
			{ { V(0.18, 2.2, 0), V(0.15, 2.1, 0), V(0.14, 2.01, 0) }, { 0.002, 0.008, 0.011 }, true },
			{ { V(-0.12, 2.17, 0), V(-0.1, 2.09, 0), V(-0.07, 2.01, 0) }, { 0.002, 0.007, 0.01 }, true },
			{ { V(0.4, 2.2, 0), V(0.37, 2.11, 0), V(0.35, 2.02, 0) }, { 0.002, 0.007, 0.01 }, true },
		})
		local function fold(x: number, y: number, _: number): number
			return folds(x, y, 0)
		end
		if not few then
			Cut.split(shirt, outer(fold), w.ink)
		end
		w:Put(shirt, {
			name = "shirt",
			bind = bind,
			line = INK,
			thin = if few then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if Skirt.inside(x, z, a, k) then
						return -1
					end
					local around = math.atan2(x, -z)
					return max(
						-x - 0.41 + 0.05 * math.sin(y * 9),
						fold(x + 0.024, y + 0.01, z) + 0.016,
						-- Below the fold over the band, and under the arms.
						min(2.1 + 0.02 * math.sin(around * 6) - y, y - 1.99),
						if z < 0 then min(y - 2.9 + 0.1 * abs(x), 0.3) else y - 2.88 + 0.1 * abs(x)
					)
				end,
			},
		})
		local column = {}
		for i, row in SHIRT do
			column[#SHIRT - i + 1] = row
		end
		-- (The top of her shoulders, between the shirt and the sleeve.)
		w:Cover(Field.pair(Field.rod({ 0.36, 2.86, 0 }, { 0.5, 2.84, 0 }, 0.25, 0.25)))
		w:Cover(function(x, y, z)
			return max(Field.column(column, 0.02)(x, y, z) - 0.03, y - 2.97)
		end)

		-- ── The round neck ──
		w:Put(
			Loft.make(
				if few
					then {
						{ 2.99, 0.335, 0.3, 0.315 },
						{ 3.04, 0.34, 0.305, 0.32 },
						{ 3.09, 0.29, 0.27, 0.28 },
					}
					else {
						{ 2.985, 0.325, 0.29, 0.31 },
						{ 3.0, 0.35, 0.312, 0.33 },
						{ 3.035, 0.352, 0.315, 0.332 },
						{ 3.075, 0.33, 0.3, 0.315 },
						{ 3.085, 0.3, 0.28, 0.29 },
						{ 3.05, 0.268, 0.255, 0.265 },
					},
				{
					sides = if few then 9 else 22,
					bottom = false,
					top = false,
					crisp = 100,
					colour = sky,
					lift = function(degrees)
						return -0.05 * max(0, math.cos(math.rad(degrees))) ^ 1.5
					end,
				}
			),
			{
				name = "neck",
				bind = Torso.bind(w),
				far = true,
				line = 0.03,
				thin = if few then false else nil,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						return max(-x - 0.2, if z < 0 then y - 3.02 else -0.1)
					end,
				},
			}
		)

		-- ── The sleeves ──
		local inside = Lay.tone(Lay.tone(sky))
		local sleeve = Loft.make(SLEEVE, {
			sides = if few then 8 else 18,
			bottom = false,
			crisp = 60,
			colour = { inside, w.ink, white },
		})
		local function band(from: number, to: number): any
			return function(x: number, y: number, z: number)
				return if (x - 0.03) ^ 2 + z * z < 0.06 then -0.3 else min(y - LOW - from, LOW + to - y)
			end
		end
		if few then
			Cut.split(sleeve, band(-0.02, 0.1), sky)
		else
			Cut.split(sleeve, band(-0.02, 0.129), w.ink)
			Cut.split(sleeve, band(0.092, 0.121), orange)
			Cut.split(sleeve, band(-0.02, 0.08), sky)
			-- The seam round the shoulder, and two folds that run from it.
			local soft = Cut.strokes({
				{
					{ V(0.17, -0.1, 0), V(0.16, -0.2, 0), V(0.1, -0.31, 0) },
					{ 0.003, 0.012, 0.002 },
					true,
				},
				{
					{ V(-0.02, -0.06, 0), V(0.0, -0.13, 0), V(-0.01, -0.2, 0) },
					{ 0.003, 0.01, 0.002 },
					true,
				},
			})
			Cut.split(sleeve, function(x, y)
				return soft(x, y, 0)
			end, w.ink)
		end
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			far = true,
			line = INK,
			thin = if few then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y, z)
					return max(
						-x - 0.1 - 0.12 * (y - LOW),
						LOW + 0.03 + 0.02 * math.sin(math.atan2(z, x) * 4) - y
					)
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.both(
						0,
						Field.rod({ 0, 0.02, 0 }, { 0, LOW, 0 }, 0.31, 0.27),
						Field.plane(0, -1, 0, -LOW - 0.03)
					),
					w.Figure.bind("rightshoulder")
				)
			)
		)
	end,
}
