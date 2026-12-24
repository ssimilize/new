--!native
-- Plank Stompers: big black captain's boots with broad tops turned down over them, a golden border that swings around their edge.
-- All places are read off the sheet (tools/cells.py crosswind grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Tint = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Tint)

local INK = 0.034

return {
	id = "plankstompers",
	slot = "shoes",
	name = "Plank Stompers",
	set = "crosswind",
	tier = 3,
	channels = { "accent", "metal" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c, mix = w.colours, w.Colour.mix
		local black, done = Lay.night(w, mix(c.accent, 0x2B262D, 0.82))
		local gold = Tint.seen(c.metal, black, 0.2)
		local X = 0.345
		local FOOT = {
			{ 0.012, 0.16, 0.48, 0.26, X, 0, 2.3 },
			{ 0.014, 0.265, 0.62, 0.36, X, 0, 2.4 },
			{ 0.055, 0.298, 0.665, 0.395, X, 0, 2.4 },
			{ 0.16, 0.31, 0.685, 0.41, X, 0, 2.4 },
			{ 0.32, 0.311, 0.685, 0.41, X, 0, 2.4 },
			{ 0.44, 0.3, 0.65, 0.4, X, 0, 2.3 },
			{ 0.53, 0.27, 0.615, 0.37, X, 0, 2.2 },
			{ 0.585, 0.22, 0.52, 0.31, X, 0, 2.1 },
			{ 0.61, 0.14, 0.36, 0.22, X, 0, 2 },
		}
		local rows = FOOT
		if w.far then
			rows = { FOOT[2], FOOT[4], FOOT[6], FOOT[8] }
		end
		local boot = Loft.make(rows, { sides = if w.far then 10 else 22, crisp = 60, colour = black })
		local LINE = 0.165
		Cut.line(boot, function(x, y)
			return y - LINE + 0.03 * ((x - X) / 0.31) ^ 2
		end, INK * 0.6, w.ink)
		if not w.far then
			-- Under it, seen in the flight: a golden star for the course, a heel.
			local star = Cut.poly(Cut.star(0.2, 0.3, 4, 0))
			local small = Cut.poly(Cut.star(0.12, 0.35, 4, 45))
			for _, one in { small, star } do
				Lay.on(w, boot, function(x, y, z)
					return if y > 0.04 then -0.4 else one(x - X, z + 0.27)
				end, gold, 0.024)
			end
			Cut.split(boot, function(_, y, z)
				return if y > 0.04 then -0.4 else 0.017 - math.abs(z - 0.09)
			end, w.ink)
		end
		local place = w.Figure.bind("righthip"):Inverse()
		w:Put(boot, {
			name = "boot",
			on = "leg",
			at = place,
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					if y < 0.03 then
						return -1
					end
					-- The sole, the side away from the light, under the turned top.
					local top = if z < 0 then 0.5 + 0.3 * math.max(0, -z - 0.3) else 0.46
					return math.max(0.12 - y, X - 0.23 - x - 0.12 * math.max(0, -z - 0.3), y - top)
				end,
			},
		})
		w:Cover(Field.pair(Field.grow(Field.column(FOOT, 0.05), 0.02)))

		-- ── The turned top: its edge rises over the instep ──
		local WAY = {
			{ 0, 0.09 },
			{ 14, 0.075 },
			{ 36, -0.02 },
			{ 60, -0.005 },
			{ 90, 0.04 },
			{ 135, 0.005 },
			{ 180, 0.02 },
		}
		local function swing(degrees: number): number
			local a = if degrees > 180 then 360 - degrees else degrees
			for i = 2, #WAY do
				local p, q = WAY[i - 1], WAY[i]
				if a <= q[1] then
					local t = (a - p[1]) / (q[1] - p[1])
					return p[2] + (q[2] - p[2]) * t * t * (3 - 2 * t)
				end
			end
			return WAY[#WAY][2]
		end
		local TURN = {
			{ 0.62, 0.27, 0.4, 0.38, 0.365 },
			{ 0.545, 0.325, 0.485, 0.45, 0.372 },
			{ 0.555, 0.338, 0.5, 0.462, 0.374 },
			{ 0.605, 0.334, 0.505, 0.463, 0.37 },
			{ 0.63, 0.33, 0.505, 0.46, 0.368 },
			{ 0.76, 0.312, 0.505, 0.435, 0.35 },
			{ 0.9, 0.282, 0.488, 0.385, 0.325 },
			{ 0.955, 0.25, 0.46, 0.35, 0.31 },
			{ 0.95, 0.225, 0.42, 0.315, 0.305 },
			{ 0.86, 0.2, 0.36, 0.28, 0.3 },
		}
		local band = if w.far then gold else black
		local turned = Loft.make(TURN, {
			sides = if w.far then 12 else 24,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { Lay.tone(black), gold, band, band, black, black, black, black, black },
			lift = function(degrees, row)
				local share = if row <= 5 then 1 elseif row == 6 then 0.35 else 0
				return share * swing(degrees)
			end,
		})
		if not w.far then
			Lay.on(w, turned, function(x, y, z, a, _, k)
				if a and k and a * (x - 0.374) + k * z < 0 then
					return -0.4
				end
				local way =
					math.deg(math.atan2(math.abs(x - 0.374) / 0.338, -z / (if z < 0 then 0.5 else 0.46)))
				return 0.545 + swing(way) + 0.068 - y
			end, gold, INK * 0.9)
		end
		w:Put(turned, {
			name = "top",
			on = "leg",
			at = place,
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local fold = math.max(0, -z - 0.2)
					return math.max(
						0.2 - x - 0.35 * fold - 0.2 * (y - 0.6),
						y - 0.86 + 0.5 * math.abs(x - 0.31)
					)
				end,
			},
		})
		w:Cover(
			Field.pair(
				Field.column({ { 0.5, 0.33, 0.49, 0.45, 0.372 }, { 0.93, 0.27, 0.46, 0.36, 0.312 } }, 0.03)
			)
		)
		done()
	end,
}
