--!native
-- Tin Soldiers: round black boots with a painted shine on each toe, two golden buttons outside, and a gear under the sole.
-- All places are read off the sheet (tools/cells.py windup grid 3.4 0).
local Foot = require(script.Parent.Parent.Parent.Build.Foot)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Stud = require(script.Parent.Parent.Parent.Build.Stud)
local V = Vector3.new

local INK = 0.035

return {
	id = "tinsoldiers",
	slot = "shoes",
	name = "Tin Soldiers",
	set = "windup",
	tier = 2,
	channels = { "metal", "glow", "second" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local c = w.colours
		local gold = mix(c.metal, c.glow, 0.5)
		-- Black paint on tin.
		local black, done = Lay.night(w, mix(w.ink, 0x34343C, 0.72))
		local X = 0.34
		local ROWS = {
			{ 0.012, 0.1, 0.36, 0.2, X, 0, 2.2 },
			{ 0.012, 0.25, 0.53, 0.33, X, 0, 2.3 },
			{ 0.045, 0.283, 0.572, 0.362, X, 0, 2.4 },
			{ 0.11, 0.293, 0.59, 0.374, X, 0, 2.4 },
			{ 0.2, 0.293, 0.595, 0.374, X, 0, 2.4 },
			{ 0.3, 0.29, 0.59, 0.37, X, 0, 2.3 },
			{ 0.4, 0.281, 0.562, 0.36, X, 0, 2.2 },
			{ 0.48, 0.27, 0.508, 0.345, X, 0, 2.1 },
			{ 0.545, 0.257, 0.43, 0.325, X, 0, 2 },
			{ 0.6, 0.24, 0.33, 0.3, X, 0, 2 },
			{ 0.655, 0.215, 0.245, 0.255, X, 0, 2 },
			{ 0.7, 0.19, 0.21, 0.22, X, 0, 2 },
		}
		local rows = ROWS
		if w.far then
			rows = { ROWS[2], ROWS[4], ROWS[6], ROWS[8], ROWS[10], ROWS[12] }
		end
		local boot = Loft.make(rows, { sides = if w.far then 10 else 24, crisp = 60, colour = black })
		-- One painted light on the toe, one behind.
		local light = mix(black, 0xFFFFFF, 0.8)
		Cut.split(boot, function(x, y, z)
			if z > -0.2 then
				return -0.3
			end
			local u, v = (x - X) / 0.155, (y - 0.455) / 0.062
			return (1 - (math.abs(u) ^ 2.6 + math.abs(v) ^ 2.6) ^ (1 / 2.6)) * 0.062
		end, light)
		local glint = Cut.poly({
			{ 0.47, 0.53 },
			{ 0.53, 0.5 },
			{ 0.5, 0.37 },
			{ 0.465, 0.385 },
			{ 0.4, 0.475 },
			{ 0.3, 0.505 },
		})
		Cut.split(boot, function(x, y, z)
			return if z < 0.12 then -0.3 else glint(x, y)
		end, light)
		if not w.far then
			-- Its rim lies in the line of the trousers.
			Cut.split(boot, function(_, y)
				return y - 0.605
			end, w.ink)
			-- The welt of the sole, a bow over the instep.
			Cut.line(boot, function(_, y, z)
				return y - 0.165 - 0.02 * math.max(0, z)
			end, INK * 0.75, w.ink)
			Cut.split(boot, function(_, y, z)
				if z > 0.02 or y < 0.4 then
					return -0.3
				end
				local far = math.sqrt((z + 0.42) ^ 2 + ((y - 0.17) * 0.95) ^ 2)
				return math.min(0.011 - math.abs(far - 0.4), y - 0.42)
			end, w.ink)
			Cut.split(boot, function(x, y, z)
				return if x < X
					then -0.3
					else 0.085 - math.sqrt((z - 0.09) ^ 2 + (math.abs(y - 0.3875) - 0.0875) ^ 2)
			end, w.ink)
			-- Under it: a golden gear.
			local teeth = {}
			for i = 0, 31 do
				local a = i / 32 * 2 * math.pi
				local r = if i % 4 < 2 then 0.2 else 0.15
				teeth[i + 1] = { math.sin(a) * r, math.cos(a) * r }
			end
			local gear = Cut.poly(teeth)
			Cut.split(boot, function(x, y, z)
				if y > 0.03 then
					return -0.3
				end
				local far = math.sqrt((x - X) ^ 2 + (z + 0.2) ^ 2)
				return math.min(gear(x - X, z + 0.2), far - 0.07)
			end, gold)
			Cut.split(boot, function(_, y, z)
				return if y > 0.04 then -0.3 else 0.014 - math.abs(z - 0.08)
			end, w.ink)
		end
		local place, follow = w.Figure.bind("righthip"):Inverse(), Foot.bind(w)
		w:Put(boot, {
			name = "boot",
			on = "leg",
			at = place,
			bind = follow,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, _: number): number
					return if y < 0.04 then -1 else math.max(0.12 - y, X - 0.2 - x, y - 0.61)
				end,
			},
		})
		if not w.far then
			local list = {}
			for _, one in { { 0.475, 0.265 }, { 0.3, 0.288 } } do
				table.insert(
					list,
					{ at = V(X + one[2] - 0.004, one[1], 0.09), out = V(1, 0.15, 0.25), r = 0.056 }
				)
			end
			w:Put(Stud.make(w, list, { colour = gold, sides = 9 }), {
				name = "button",
				on = "leg",
				at = place,
				bind = follow,
				line = 0.026,
				tones = { tint = Lay.tone },
				far = false,
				thin = false,
			})
		end
		w:Cover(Field.pair(Field.grow(Field.column(ROWS, 0.05), 0.02)))
		done()
	end,
}
