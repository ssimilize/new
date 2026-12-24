--!native
-- Half an Egg: the lower half of the shell she came out of, worn as very round shorts on two braces.
-- Stiff as an eggshell: it does not bend, the legs swing under it like the tongue of a bell.
local Egg = require(script.Parent.Parent.Parent.Build.Egg)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local V = Vector3.new

local INK = 0.036

return {
	id = "eggshorts",
	slot = "bottom",
	name = "Half an Egg",
	set = "hatched",
	tier = 3,
	channels = { "main", "accent", "glow" },
	seat = "own",
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local shell = c.main
		-- White in the lilac shade of the sheet, as the shell on her head has it.
		local function tint(colour: number): number
			return if colour == c.main and w.Colour.bright(colour) > 0.9
				then w.Colour.mix(colour, 0xB9A6E4, 0.5)
				else Lay.tone(colour)
		end
		local inside = Lay.tone(tint(shell))
		local TEETH = 12
		-- (24 sides: a corner on every tip and in every notch of the broken edge.)
		local rows = {
			{ 1.33, 0.2, 0.16, 0.16 },
			{ 1.345, 0.5, 0.4, 0.4 },
			{ 1.4, 0.645, 0.535, 0.54 },
			{ 1.5, 0.755, 0.67, 0.68 },
			{ 1.62, 0.825, 0.76, 0.77 },
			{ 1.78, 0.866, 0.81, 0.82 },
			{ 1.94, 0.872, 0.82, 0.83 },
			{ 2.085, 0.845, 0.795, 0.805 },
			{ 2.085, 0.8, 0.75, 0.76 },
			{ 1.92, 0.81, 0.76, 0.77 },
			{ 1.8, 0.55, 0.5, 0.45 },
		}
		local cup = Loft.make(rows, {
			sides = 2 * TEETH,
			top = false,
			crisp = 50,
			lift = function(degrees, row)
				return if row == 8 or row == 9 then 0.085 * math.cos(math.rad(degrees * TEETH)) else 0
			end,
			colour = function(row)
				return if row < 8 then shell elseif row == 8 then w.Colour.mix(shell, inside, 0.4) else inside
			end,
		})
		-- Where she knocked from inside: cracks behind, one long and one short (and nobody could take it for skin).
		local CRACKS = {
			{
				{ 0.26, 2.0 },
				{ 0.34, 1.87 },
				{ 0.17, 1.8 },
				{ 0.27, 1.66 },
				{ 0.09, 1.55 },
				{ 0.17, 1.43 },
				{ 0.1, 1.34 },
			},
			{ { 0.34, 1.87 }, { 0.5, 1.83 }, { 0.53, 1.72 } },
			{ { 0.17, 1.8 }, { 0.03, 1.8 }, { -0.03, 1.69 }, { -0.14, 1.68 } },
			{ { 0.27, 1.66 }, { 0.4, 1.6 }, { 0.36, 1.48 }, { 0.46, 1.42 }, { 0.4, 1.34 } },
			{ { -0.62, 2.0 }, { -0.54, 1.88 }, { -0.6, 1.8 } },
		}
		local strokes = {}
		for _, line in CRACKS do
			for n = 2, #line do
				table.insert(strokes, { line[n - 1], line[n], (#line - n + 1) / #line })
			end
		end
		local thick = if w.far then 0.018 else 0.0145
		Cut.split(cup, function(x, y, z)
			if z < 0.2 or x * x + z * z < 0.36 then
				return -0.2
			end
			local best = -0.2
			for _, one in strokes do
				local a, b = one[1], one[2]
				local dx, dy = b[1] - a[1], b[2] - a[2]
				local t = math.clamp(((x - a[1]) * dx + (y - a[2]) * dy) / (dx * dx + dy * dy), 0, 1)
				local far = math.sqrt((x - a[1] - dx * t) ^ 2 + (y - a[2] - dy * t) ^ 2)
				best = math.max(best, thick * (0.55 + 0.6 * one[3]) - far)
			end
			return best
		end, w.ink)
		w:Put(cup, {
			name = "shell",
			bind = Torso.bind(w),
			line = INK,
			thin = false,
			far = true,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number, z: number): number
					-- One big round shadow below; it climbs on the side that looks away from the light.
					local side = math.max(-x, 0) / 0.87
					return 1.53 + 0.05 * math.cos(math.atan2(x, -z) * 2) + 0.24 * side * side - y
				end,
			},
		})

		-- ── The legs of it: a cuff each ──
		local cuff = Loft.make({
			{ 1.34, 0.23, 0.29, 0.29, 0.345 },
			{ 1.225, 0.265, 0.345, 0.345, 0.35 },
			{ 1.215, 0.3, 0.395, 0.395, 0.355 },
			{ 1.25, 0.318, 0.42, 0.42, 0.357 },
			{ 1.33, 0.318, 0.425, 0.425, 0.355 },
			{ 1.4, 0.29, 0.4, 0.4, 0.34 },
			{ 1.48, 0.22, 0.32, 0.32, 0.32 },
		}, {
			sides = if w.far then 12 else 22,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { inside, shell },
		})
		-- Its hem.
		Cut.line(cuff, function(_, y)
			return y - 1.3
		end, 0.022, w.ink)
		w:Put(cuff, {
			name = "cuff",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = INK,
			tones = {
				tint = tint,
				drawn = function()
					return 1
				end,
			},
		})

		-- ── Two buttons hold the braces ──
		local at, turn = V(0.445, 2.06, -0.665), CFrame.Angles(math.rad(-6), math.rad(-31), 0)
		local button = Egg.make(w, { { at = at, r = { 0.128, 0.128, 0.055 }, turn = turn } }, {
			colour = c.accent,
			sides = if w.far then 8 else 16,
			rings = if w.far then 4 else 6,
		})
		local face = turn:Inverse()
		Lay.on(w, button, function(x, y, z)
			local p = face * (V(x, y, z) - at)
			return 0.088 - math.sqrt(p.X * p.X + p.Y * p.Y)
		end, c.glow, 0.02)
		w:Put(button, {
			name = "button",
			pair = true,
			bind = Torso.bind(w),
			line = 0.03,
			thin = false,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number, z: number): number
					local p = face * (V(x, y, z) - at)
					return -p.X * 0.6 - p.Y * 0.8 - 0.035
				end,
			},
		})
		w:Cover(
			Field.column(
				{ { 1.12, 0.74, 0.5, 0.5 }, { 1.35, 0.76, 0.55, 0.55 }, { 2.0, 0.8, 0.74, 0.74 } },
				0.02
			)
		)
	end,
}
