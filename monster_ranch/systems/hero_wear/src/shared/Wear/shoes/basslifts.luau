--!native
-- Bass Lifts: platform boots. A thick sole of light, a violet boot, white straps with cyan ends; a star under each sole.
-- Places are read off the sheet (tools/cells.py encore back:9 front:13,26 side:5).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034

return {
	id = "basslifts",
	slot = "shoes",
	name = "Bass Lifts",
	set = "encore",
	tier = 3,
	channels = { "second", "main", "glow" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local X = 0.316 -- (Her left side begins at 0: no ink of the right one may lie there, or the other foot pulls at it.)
		local boot = Field.column({
			{ 0.3, 0.268, 0.575, 0.325, X, 0, 2.35 },
			{ 0.44, 0.27, 0.585, 0.325, X, 0, 2.35 },
			{ 0.53, 0.27, 0.565, 0.316, X, 0, 2.3 },
			{ 0.61, 0.264, 0.495, 0.308, X, 0, 2.2 },
			{ 0.69, 0.257, 0.385, 0.302, X, 0, 2.1 },
			{ 0.76, 0.257, 0.335, 0.304, X, 0, 2.1 },
			{ 0.87, 0.27, 0.342, 0.314, X, 0, 2.1 },
			{ 0.96, 0.276, 0.35, 0.322, X, 0, 2.1 },
		}, 0.05)
		-- A stiff boot: all of it goes with the foot, only its upper end with the shin.
		local index = w.Figure.INDEX
		local function stiff(x: number, y: number, _: number, out: { number }): number
			local t = math.clamp((y - 0.5) / 0.42, 0, 1)
			t = t * t * (3 - 2 * t)
			out[1], out[2] = if x > 0 then index.rightankle else index.leftankle, 1 - t
			out[3], out[4] = if x > 0 then index.rightknee else index.leftknee, t
			return 2
		end
		-- Where the white lies the boot is a little thicker.
		local PAD = 0.285 -- the middle of the pad in front
		local function box(u: number, v: number, hu: number, hv: number, round: number): number
			local a, b = math.abs(u) - hu + round, math.abs(v) - hv + round
			return round - math.sqrt(math.max(a, 0) ^ 2 + math.max(b, 0) ^ 2) - math.min(math.max(a, b), 0)
		end
		local function pad(x: number, y: number, z: number): number
			return if z > -0.1 then -0.3 else box(x - PAD, y - 0.845, 0.145, 0.115, 0.03)
		end
		-- The strap runs from under the pad around her outer side.
		local function strap(x: number, y: number, z: number): number
			return if x < PAD then -0.3 else box(z + 0.245, y - 0.81, 0.275, 0.095, 0.03)
		end
		-- The white on the instep: larger on the outer side; the tongue over it.
		local function instep(x: number, y: number, z: number): number
			if y > 0.76 or z > 0 then
				return -0.3
			end
			local far = if x > X then 0.215 else 0.13
			local mid = if x > X then -0.285 else -0.38
			local side = 1 - math.sqrt(((z - mid) / far) ^ 2 + ((y - 0.61) / 0.135) ^ 2)
			-- In front both ends run together under the tongue.
			local front = box(x - PAD, y - 0.62, 0.16, 0.11, 0.05)
			return math.max(side * 0.12, if z < -0.3 then front else -0.3)
		end
		local function tongue(x: number, y: number, z: number): number
			return if z > -0.2 then -0.3 else box(x - PAD, y - 0.64, 0.122, 0.115, 0.03)
		end
		local function heel(x: number, y: number, z: number): number
			return if z < 0.1 or y > 0.7 then -0.3 else box(x - X, y - 0.42, 0.2, 0.18, 0.09)
		end
		local form = Lay.swell(w, boot, function(x, y, z)
			return math.max(pad(x, y, z), strap(x, y, z))
		end, 0.03)
		local upper = w.Skin.over(
			form,
			{ X - 0.4, 0.25, -0.7, X + 0.4, 1.02, 0.45 },
			0.1,
			{ colour = c.second, net = if w.far then nil else 1 }
		)
		Lay.on(w, upper, instep, c.main, INK * 0.8)
		Lay.on(w, upper, tongue, c.main, INK * 0.8)
		Lay.on(w, upper, heel, c.main, INK * 0.8)
		Lay.on(w, upper, strap, c.main, INK)
		-- Its end is cyan.
		Cut.split(upper, function(x, y, z)
			return math.min(strap(x, y, z) - INK / 2, math.max(z + 0.065, 0.2 - (x - PAD)))
		end, c.glow)
		Lay.on(w, upper, pad, c.main, INK)
		Cut.split(upper, function(x, y, z)
			return math.min(pad(x, y, z) - INK / 2, 0.047 - math.abs(y - 0.795))
		end, c.glow)
		Cut.split(upper, function(x, y, z)
			return if pad(x, y, z) < 0
				then -0.2
				else math.min(0.026 - math.abs(y - 0.79), 0.085 - math.abs(x - PAD))
		end, w.Colour.mix(c.glow, c.main, 0.45))
		-- The legging goes in here; and the line on the sole.
		Cut.split(upper, function(_, y)
			return y - 0.945
		end, w.ink)
		local function top(x: number, z: number): number
			-- One looks a little down on the sole: its edge is lower in front of the toes.
			return 0.375 + 0.05 * math.clamp((z + 0.35) / 0.4, 0, 1) + 0.03 * ((x - X) / 0.3) ^ 2
		end
		Cut.split(upper, function(x, y, z)
			return top(x, z) + 0.032 - y
		end, w.ink)
		w:Put(upper, {
			name = "boot",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = stiff,
			-- Nothing of it below: it would come through the sole.
			line = if w.far
				then INK
				else function(_, y)
					return if y < 0.4 then 0 else INK
				end,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local low = top(x, z) + 0.06 - y
					local under = 0.7 - y
					return math.max(
						low,
						if instep(x, y, z) < 0 and z > -0.3 then -1 else math.min(under, y - 0.68)
					)
				end,
			},
		})

		-- The sole.
		local SOLE = { 0.28, 0.605, 0.37 }
		local function row(y: number, less: number): any
			return { y, SOLE[1] - less, SOLE[2] - less, SOLE[3] - less, X, 0, 2.5 }
		end
		local sole = Loft.make({ row(0.0, 0.05), row(0.05, 0.005), row(0.375, 0), row(0.385, 0.06) }, {
			sides = if w.far then 14 else 30,
			crisp = 60,
			colour = { c.glow, c.glow, w.ink },
			lift = function(degrees, i)
				if i < 3 then
					return 0
				end
				local s, k = math.sin(math.rad(degrees)), -math.cos(math.rad(degrees))
				return top(X + s * SOLE[1], k * (if k < 0 then SOLE[2] else SOLE[3])) - 0.375
			end,
		})
		local star = Cut.poly(Cut.star(0.2, 0.46, 5))
		local function under(rule: any): any
			return function(x, y, z)
				return if y > 0.02 then -0.2 else rule(x, y, z)
			end
		end
		Lay.on(
			w,
			sole,
			under(function(x, _, z)
				return star(x - X, -z - 0.12)
			end),
			c.main,
			INK * 0.8
		)
		w:Put(sole, {
			name = "sole",
			far = true,
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = stiff,
			thin = false,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(_, y): number
					return if y < 0.02 then -1 else 0.075 - y
				end,
			},
		})
		w:Cover(Field.pair(Field.grow(boot, 0.03)))
		w:Cover(Field.pair(Field.column({ { -0.1, 0.3, 0.6, 0.38, X }, { 0.4, 0.3, 0.6, 0.38, X } }, 0.01)))
	end,
}
