--!native
--[[
	Runway Lights: the trousers of the padded suit: cream in front, lilac behind, slate inside, and down each side four mint dashes, like the
	lights that show a plane where the ground begins. Glossy plates on the knees, a slate belt with a small box at each hip and a golden
	switch for a buckle. Nobody has asked what it switches. Measures: design/hero/anime/pilotzero.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Pilot = require(Build.Pilot)
local Torso = require(Build.Torso)
local Puff = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Puff)

local INK = 0.034
local abs, max, min, sqrt, rad = math.abs, math.max, math.min, math.sqrt, math.rad
local X = 0.33
local HIPS = {
	{ 1.38, 0.36, 0.29, 0.3 },
	{ 1.52, 0.46, 0.35, 0.385 },
	{ 1.68, 0.48, 0.385, 0.415 },
	{ 1.84, 0.468, 0.395, 0.4 },
	{ 1.98, 0.45, 0.375, 0.375 },
	{ 2.05, 0.44, 0.365, 0.365 },
}
local LEG = {
	{ 0.44, 0.2, 0.215, 0.23, X },
	{ 0.7, 0.212, 0.24, 0.262, X },
	{ 0.92, 0.222, 0.262, 0.272, X },
	{ 1.05, 0.23, 0.276, 0.276, X },
	{ 1.25, 0.248, 0.302, 0.306, X },
	{ 1.48, 0.25, 0.318, 0.33, X - 0.02 },
	{ 1.75, 0.22, 0.31, 0.32, X - 0.05 },
}
local DASHES = { { 0.72, 0.86 }, { 0.98, 1.14 }, { 1.26, 1.42 }, { 1.54, 1.7 } }

return {
	id = "lightstrips",
	slot = "bottom",
	name = "Runway Lights",
	set = "pilotzero",
	tier = 2,
	seat = "own",
	channels = { "main", "second", "accent", "metal", "glow" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local far = w.far
		local p, done = Pilot.paint(w)
		local tint = Pilot.tint(w)

		local hips, leg = Field.column(HIPS, 0.08), Field.column(LEG, 0.03)
		local whole = Field.join(0.07, hips, leg)
		local half = Field.both(0.02, whole, Field.plane(-1, 0, 0, 0.012))
		local shape = w.Skin.over(
			half,
			{ -0.08, 0.36, -0.55, 0.72, 2.14, 0.58 },
			if far then 0.13 else 0.132,
			{ colour = p.lilac }
		)
		-- Degrees around the leg: 0 in front, 90 outside, 180 behind, below 0 inside; higher up around the hips.
		local function around(x: number, y: number, z: number): number
			local m = X * math.clamp((1.95 - y) / 0.5, 0, 1)
			return math.deg(math.atan2(x - m, -z))
		end
		local STUDS = 0.0047 -- a degree on the leg
		-- Slate inside; higher than the crotch it runs out between front and back.
		local function inner(x: number, y: number, z: number): number
			local a = around(x, y, z)
			local away = if a < 0 then -a else 360 - a
			return min((37 - abs(away - 92)) * STUDS, 1.5 - y + 0.3 * abs(z))
		end
		local function cream(x: number, y: number, z: number): number
			local a = around(x, y, z)
			return (76 - abs(a)) * STUDS
		end
		local function band(x: number, y: number, z: number): number
			return 0.062 - abs(around(x, y, z) - 90) * STUDS
		end
		Lay.on(w, shape, cream, p.cream, INK)
		Lay.on(w, shape, inner, p.slate, INK)
		Lay.on(w, shape, band, p.slate, 0.03)
		Cut.split(shape, function(x, y, z)
			return min(
				(if far then 0.05 else 0.03) - abs(around(x, y, z) - 90) * STUDS,
				Pilot.dash(y, DASHES)
			)
		end, p.mint)
		-- Padded cloth: seams between the cushions, in front and behind.
		local function seams(x: number, y: number, z: number): number
			if z < 0 then
				-- Two over the knee; one in the groin, towards the hip.
				local a = abs(y - 1.36 - 0.1 * (x - X))
				return min(a, abs(y - 1.62 - 0.3 * (x - 0.1)))
			end
			-- Behind: the yoke below the belt, the fold under the seat, two on the leg.
			local yoke = abs(y - 1.75 - 0.12 * min(x, 0.4))
			local fold = abs(y - 1.4 + 0.12 * (x - 0.3))
			return min(yoke, fold, abs(y - 1.17), abs(y - 0.94))
		end
		local thick = if far then 0.024 else 0.0145
		Cut.split(shape, function(x, y, z)
			if abs(z) < 0.05 then
				return -0.1
			end
			return min(thick - seams(x, y, z), max(-band(x, y, z), 0) + 0.001 - max(inner(x, y, z), 0) * 9)
		end, w.ink)
		-- The middle seam, and the last line of the leg.
		Cut.split(shape, function(x, y)
			return if y < 1.42 then -0.1 else (if far then 0.03 else 0.017) - abs(x)
		end, w.ink)
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = "half",
			line = if far
				then INK
				else function(x, y, z)
					-- (Thin over the seat: when a leg goes back it folds there, and a thick line would come through as scribble.)
					local fold = if z > 0.1
						then max(0, 1 - sqrt((x - 0.27) ^ 2 + (y - 1.62) ^ 2) / 0.3)
						else 0
					return INK
						* (1 - 0.85 * fold)
						* max(math.clamp((x - 0.02) / 0.06, -0.4, 1), math.clamp((1.5 - y) / 0.06, -0.4, 1))
				end,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number, z: number): number
					-- Under the belt, at the lower edge of each cushion, inside of the leg.
					local low = -1
					if z < 0 then
						low = max(
							min(y - 1.36 - 0.1 * (x - X), 1.41 + 0.1 * (x - X) - y),
							min(y - 1.62 - 0.3 * (x - 0.1), 1.67 + 0.3 * (x - 0.1) - y)
						)
					else
						low = max(
							min(y - 1.4 + 0.12 * (x - 0.3), 1.47 - 0.12 * (x - 0.3) - y),
							min(y - 1.17, 1.215 - y),
							min(y - 0.94, 0.985 - y)
						)
					end
					return max(
						y - 1.81,
						low,
						if y < 1.4 then X - 0.13 - x else -1,
						if z < 0 then 0.86 - y else -1
					)
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.1, hips, Field.pair(leg)), 0.1))
		w:Cover(
			Field.pair(
				Field.column(
					{ { 0.5, 0.26, 0.3, 0.3, X }, { 1.1, 0.33, 0.36, 0.36, X }, { 1.7, 0.36, 0.42, 0.44, X } },
					0.02
				)
			)
		)
		w:Cover(Field.both(0, Field.grow(hips, 0.14), Field.plane(0, 1, 0, 2.02)))

		-- ── The knee plate: a glossy shell that goes with the shin ──
		local index = w.Figure.INDEX
		local knee = Loft.make({
			{ -0.045, 0.19, 0.23, 0.23 },
			{ 0.02, 0.198, 0.245, 0.245 },
			{ 0.062, 0.16, 0.2, 0.2 },
			{ 0.088, 0.085, 0.105, 0.105 },
		}, {
			sides = if far then 7 else 16,
			bottom = false,
			crisp = 100,
			colour = { p.lilac, p.lilac, p.cream },
		})
		if not far then
			Cut.split(knee, function(x, y, z)
				return if y < 0.03 then -0.3 else 0.013 - abs(1 - sqrt((x / 0.16) ^ 2 + (z / 0.2) ^ 2)) * 0.18
			end, w.ink)
		end
		w:Put(Puff.at(knee, CFrame.new(X + 0.005, 1.03, -0.272) * CFrame.Angles(rad(-90), 0, 0)), {
			name = "knee",
			pair = true,
			finish = "satin",
			bind = function(x, _, _, out)
				local side = if x > 0 then "right" else "left"
				out[1], out[2], out[3], out[4] = index[side .. "hip"], 0.5, index[side .. "knee"], 0.5
				return 2
			end,
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number): number
					return max(0.86 - y + 0.25 * abs(x - X), X - 0.12 - x)
				end,
			},
		})

		-- ── The belt with its two boxes and the switch ──
		local bind = Torso.bind(w)
		local belt = Loft.make({
			{ 1.86, 0.44, 0.37, 0.37 },
			{ 1.862, 0.505, 0.442, 0.442 },
			{ 1.885, 0.518, 0.455, 0.455 },
			{ 1.98, 0.518, 0.455, 0.45 },
			{ 2.003, 0.505, 0.442, 0.437 },
			{ 2.005, 0.44, 0.37, 0.37 },
		}, { sides = if far then 12 else 22, bottom = false, top = false, crisp = 60, colour = p.slate })
		w:Put(belt, {
			name = "belt",
			bind = bind,
			line = INK,
			far = true,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number): number
					return max(1.895 - y, -x - 0.38)
				end,
			},
		})
		local box = Loft.make({
			{ -0.1, 0.085, 0.1, 0.1, 0, 0, 5 },
			{ -0.085, 0.1, 0.115, 0.115, 0, 0, 5 },
			{ 0.085, 0.1, 0.115, 0.115, 0, 0, 5 },
			{ 0.1, 0.085, 0.1, 0.1, 0, 0, 5 },
		}, { sides = if far then 8 else 12, crisp = 50, colour = p.cream })
		if not far then
			Cut.split(box, function(_, y)
				return 0.011 - abs(y - 0.035)
			end, w.ink)
		end
		Cut.split(box, function(x, y, z)
			return if x < 0.05 then -0.3 else min(0.024 - abs(y + 0.035), 0.055 - abs(z))
		end, p.mint)
		w:Put(Puff.at(box, CFrame.new(0.555, 1.9, 0.03) * CFrame.Angles(0, 0, rad(-4))), {
			name = "box",
			pair = true,
			bind = bind,
			finish = "satin",
			line = 0.03,
			far = true,
			thin = false,
			tones = {
				tint = tint,
				shine = 0,
				drawn = function(_: number, y: number, z: number): number
					return max(1.84 - y, z - 0.1)
				end,
			},
		})
		local buckle = Loft.make({
			{ -0.03, 0.115, 0.088, 0.088, 0, 0, 4 },
			{ 0.035, 0.115, 0.088, 0.088, 0, 0, 4 },
			{ 0.052, 0.098, 0.072, 0.072, 0, 0, 4 },
		}, { sides = if far then 8 else 12, bottom = false, crisp = 60, colour = p.gold })
		if not far then
			-- A switch: a dark slot, a pale knob at one end of it.
			Cut.split(buckle, function(x, y, z)
				return if y < 0.03 then -0.3 else Pilot.pad(x, z, 0.075, 0.034, 0.034)
			end, w.ink)
			Cut.split(buckle, function(x, y, z)
				return if y < 0.03 then -0.3 else 0.03 - sqrt((x - 0.038) ^ 2 + z * z)
			end, p.pale)
		end
		w:Put(Puff.at(buckle, CFrame.new(0, 1.932, -0.46) * CFrame.Angles(rad(-90), 0, 0)), {
			name = "buckle",
			bind = bind,
			finish = "gold",
			line = 0.028,
			far = true,
			thin = false,
			tones = {
				drawn = function(x: number, y: number): number
					return 1.875 - y - 0.1 * x
				end,
			},
		})
		done()
	end,
}
