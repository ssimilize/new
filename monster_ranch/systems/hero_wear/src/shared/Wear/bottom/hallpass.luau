--!native
-- Hall Pass Trousers: wide plum trousers, gathered into the boots, a deep pleat down the front of each leg. The hall pass itself
-- looks out of the back pocket.
-- All places come from the shape sketch (build/tailor/nightschool/SKETCH.md).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local Leaf = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Leaf)
local V = Vector3.new

local INK = 0.034
local LEG = {
	{ 0.52, 0.2, 0.23, 0.24, 0.335 },
	{ 0.62, 0.215, 0.25, 0.262, 0.335 },
	{ 0.68, 0.27, 0.305, 0.32, 0.345 },
	{ 0.8, 0.325, 0.37, 0.385, 0.375 },
	{ 1.03, 0.345, 0.4, 0.4, 0.392 },
	{ 1.28, 0.318, 0.385, 0.38, 0.37 },
	{ 1.52, 0.275, 0.36, 0.345, 0.325 },
	{ 1.78, 0.215, 0.31, 0.32, 0.28 },
}

return {
	id = "hallpass",
	slot = "bottom",
	name = "Hall Pass Trousers",
	set = "nightschool",
	tier = 2,
	channels = { "second", "metal", "accent" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local abs, min, max = math.abs, math.min, math.max
		local c = w.colours
		local cloth, done = Lay.night(w, c.second)
		local paper = mix(c.metal, 0xFFFFFF, 0.8)
		local crease = mix(cloth, w.ink, 0.75)

		-- ── The seat ──
		local HIPS = {
			{ 1.27, 0.3, 0.27, 0.28 },
			{ 1.33, 0.49, 0.345, 0.36 },
			{ 1.46, 0.545, 0.39, 0.405 },
			{ 1.62, 0.55, 0.42, 0.42 },
			{ 1.8, 0.53, 0.425, 0.405 },
			{ 1.95, 0.5, 0.41, 0.385 },
			{ 2.0, 0.46, 0.38, 0.36 },
		}
		local hips =
			Loft.make(HIPS, { sides = if w.far then 10 else 18, top = false, crisp = 100, colour = cloth })
		Cut.split(hips, function(x, y, z)
			local thick = if w.far then 0.018 else 0.012
			return if z < 0 and y > 1.75 then -0.1 else thick - abs(x)
		end, crease)
		if not w.far then
			Cut.split(hips, function(_, y)
				return 0.009 - abs(y - 1.86)
			end, crease)
			-- The back pocket on her right.
			Cut.split(hips, function(x, y, z)
				return if z < 0.1 then -0.1 else min(0.135 - abs(x - 0.27), 0.014 - abs(y - 1.55))
			end, w.ink)
			Cut.split(hips, function(x, y, z)
				if z < 0.1 then
					return -0.1
				end
				local off = abs(x - 0.27)
				return min(0.009 - abs(min(0.13 - off, y - 1.3 - 0.38 * off)), 1.55 - y)
			end, crease)
		end
		w:Put(hips, {
			name = "trousers",
			bind = Torso.bind(w),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return max(
						y - 1.83,
						0.05 + 0.28 * max(0, 1.55 - y) - abs(x),
						if z > 0 then 1.42 - 0.3 * x * x - y else -1,
						-x - 0.4
					)
				end,
			},
		})
		w:Cover(Field.grow(Field.column({ HIPS[2], HIPS[4], HIPS[6] }, 0.02), 0.1))

		-- ── The legs ──
		local tube = Loft.make(LEG, {
			sides = if w.far then 9 else 18,
			bottom = false,
			top = false,
			crisp = 100,
			colour = cloth,
		})
		local function around(x: number, y: number, z: number): number
			-- Degrees around the leg: 0 in front, 90 outside.
			return math.deg(math.atan2(x - 0.35 - 0.04 * math.clamp((y - 0.6) / 0.4, 0, 1), -z))
		end
		-- Four folds where it is gathered: { degrees, how high }.
		local FOLDS = { { -28, 0.22 }, { 34, 0.3 }, { 84, 0.24 }, { 140, 0.3 }, { -150, 0.24 } }
		local function gathers(x: number, y: number, z: number, wide: number): number
			local a, best = around(x, y, z), -0.3
			for _, one in FOLDS do
				local up = (y - 0.62) / one[2]
				if up < 1.2 then
					local d = abs((a - one[1] - 10 * up + 180) % 360 - 180) * 0.0055
					best = max(best, wide * (1 - math.clamp(up, 0, 1.2)) - d)
				end
			end
			return best
		end
		local function pleat(x: number, _: number, z: number): number
			return if z > 0 then 0.3 else x - 0.355
		end
		if not w.far then
			Cut.split(tube, function(x, y, z)
				return max(
					gathers(x, y, z, 0.017),
					min(0.011 * math.clamp((y - 0.78) / 0.3, 0.2, 1) - abs(pleat(x, y, z)), y - 0.8)
				)
			end, w.ink)
		end
		-- (The fold under the seat: it says that this is cloth, whatever colour is chosen.)
		Cut.split(tube, function(_, y, z)
			return if z < -0.05 then -0.1 else (if w.far then 0.03 else 0.017) - abs(y - 1.3)
		end, w.ink)
		w:Put(tube, {
			name = "leg",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local a = abs(x)
					-- One side of the pleat lies deeper; the bulge over the boot; the inner side.
					local p = if z > 0 then -1 else min(0.355 - a, a - 0.3 + 0.1 * (1.1 - y), y - 0.8)
					return max(p, gathers(a, y, z, 0.05), 0.715 - y, 0.12 - a, 0.05 - abs(y - 1.6))
				end,
			},
		})
		w:Cover(
			Field.pair(
				Field.grow(
					Field.column({ { 0.5, 0.2, 0.24, 0.25, 0.33 }, LEG[4], LEG[5], LEG[6], LEG[8] }, 0.02),
					0.06
				)
			)
		)

		-- ── The hall pass ──
		if not w.far then
			local AT = CFrame.new(0.275, 1.6, 0.4) * CFrame.Angles(math.rad(-3), math.rad(16), math.rad(-9))
			local pass = Leaf.make({
				at = function(u, v)
					return AT * V((u - 0.5) * 0.17, (0.5 - v) * 0.26, 0)
				end,
				cells = { 1, 2 },
				thick = 0.02,
				colour = paper,
			})
			local back = AT:Inverse()
			local marks = Cut.strokes({
				{ { V(-0.05, 0.075, 0), V(0.05, 0.08, 0) }, { 0.011, 0.007 }, true },
				{ { V(-0.05, 0.035, 0), V(0.02, 0.037, 0) }, { 0.01, 0.006 }, true },
			})
			Cut.split(pass, function(x, y, z)
				local p = back * V(x, y, z)
				return marks(p.X, p.Y, 0)
			end, c.accent)
			w:Put(pass, {
				name = "pass",
				bind = Torso.bind(w),
				line = 0.024,
				tones = false,
			})
		end
		done()
	end,
}
