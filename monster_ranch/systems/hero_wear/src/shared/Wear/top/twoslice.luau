--!native
--[[
	Two-Slice Tummy: a round tin belly with two long lights on it. On her right arm sits the lever, below it the red dial. The
	lever sinks while the slices in the hood sink, and it jumps when they do (the same nine seconds as hat/toasterhood).
	Measured on the sheet (tools/cells.py toasted grid).
]]
local Egg = require(script.Parent.Parent.Parent.Build.Egg)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local Sleeve = require(script.Parent.Parent.Parent.Build.Sleeve)
local V = Vector3.new

local INK = 0.036
local RED = 0xD9343C -- (the one colour a toaster always has)
local SLEEVE = {
	{ -1.24, 0.2, 0.24, 0.24 },
	{ -1.02, 0.24, 0.285, 0.285 },
	{ -0.72, 0.262, 0.32, 0.32 },
	{ -0.42, 0.27, 0.34, 0.335 },
	{ -0.15, 0.262, 0.33, 0.32 },
	{ 0.02, 0.235, 0.285, 0.28 },
	{ 0.13, 0.175, 0.21, 0.21 },
	{ 0.2, 0.07, 0.09, 0.09 },
}

return {
	id = "twoslice",
	slot = "top",
	name = "Two-Slice Tummy",
	set = "toasted",
	tier = 4,
	channels = { "main", "metal" },
	make = function(w)
		local Field, Cut, Loft, Colour = w.Field, w.Cut, w.Loft, w.Colour
		local c = w.colours
		local tin, dark = c.main, c.metal
		local shine = Colour.mix(tin, 0xFFFFFF, 0.88)

		-- ── The belly ──
		local rows = {
			{ 1.5, 0.74, 0.86, 0.8 },
			{ 1.425, 0.835, 0.965, 0.905 },
			{ 1.5, 0.84, 0.98, 0.91 },
			{ 1.72, 0.83, 0.985, 0.885 },
			{ 1.95, 0.81, 0.96, 0.84 },
			{ 2.2, 0.78, 0.91, 0.765 },
			{ 2.45, 0.73, 0.83, 0.69 },
			{ 2.68, 0.675, 0.725, 0.62 },
			{ 2.86, 0.6, 0.61, 0.55 },
			{ 3.0, 0.5, 0.5, 0.47 },
			{ 3.07, 0.42, 0.42, 0.42 },
		}
		local body = Loft.make(rows, {
			sides = if w.far then 16 else 30,
			bottom = false,
			top = false,
			crisp = 60,
			colour = function(row: number): number
				return if row <= 1 then w.ink else tin
			end,
		})
		Cut.split(body, function(x, y, z)
			if z > 0 then
				return -0.3
			end
			local one = math.min(x + 0.4, -0.13 - x)
			local two = math.min(x - 0.14, 0.4 - x)
			return math.min(math.max(one, two), y - 1.66, 2.76 - y)
		end, shine)
		if not w.far then
			-- Only the end of the sleeve shows on the belly, as drawn.
			local reach = Sleeve.hanging(w, SLEEVE)
			Cut.split(body, function(x, y, z)
				local fade = math.clamp((2.2 - y) / 0.4, 0, 1)
				return if y < 1.66 or y > 2.2 then -0.1 else 0.03 * fade - math.abs(reach(x, y, z) - 0.016)
			end, w.ink)
		end
		w:Put(body, {
			name = "tin",
			bind = Skirt.close(w, 0.34),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local a = math.atan2(x, -z)
					return math.max(
						y - 2.93 + 0.02 * math.cos(a * 2),
						1.5 + 0.03 * math.cos(a * 3) - y,
						-x - 0.66
					)
				end,
			},
		})
		local under = {}
		for n = 2, #rows do
			under[n - 1] = rows[n]
		end
		w:Cover(Field.grow(Field.column(under, 0.02), 0.06))

		-- ── The sleeves: of one piece with it to look at ──
		w:Put(
			Loft.make(SLEEVE, { sides = if w.far then 9 else 18, bottom = false, crisp = 80, colour = tin }),
			{
				name = "sleeve",
				on = "arm",
				bind = "limb",
				line = INK,
				tones = {
					tint = Lay.tone,
					drawn = Lay.own(w, "arm", function(x, y)
						return math.max(-x - 0.16, -1.1 - y)
					end),
				},
			}
		)
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, -1.3, 0 }, 0.31, 0.24),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── The lever on her right arm ──
		local index = w.Figure.INDEX
		local arm = w.Figure.bind("rightshoulder")
		local OUT = 0.27
		local rail = Loft.make({
			{ -0.86, 0.05, 0.1, 0.1, OUT, 0, 6 },
			{ -0.85, 0.06, 0.12, 0.12, OUT, 0, 6 },
			{ 0.07, 0.06, 0.12, 0.12, OUT - 0.02, 0, 6 },
			{ 0.13, 0.055, 0.1, 0.1, OUT - 0.02, 0, 5 },
			{ 0.15, 0.04, 0.06, 0.06, OUT - 0.02, 0, 4 },
		}, { sides = 10, crisp = 50, colour = dark })
		Lay.on(w, rail, function(x, y, z)
			-- A small hole at its upper end.
			return if x < OUT then -0.1 else 0.05 - math.sqrt(z * z + (y - 0.03) ^ 2)
		end, Colour.mix(dark, tin, 0.35), 0.022)
		w:Put(rail, {
			name = "rail",
			on = "arm",
			side = 1,
			bind = "limb",
			line = 0.032,
			thin = false,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(_, _, z)
					return z - 0.03
				end),
			},
		})
		local down = arm:VectorToWorldSpace(V(0, -1, 0))
		local lever = w:Chain({
			name = "lever",
			kind = "own",
			above = "rightshoulder",
			points = { arm * V(OUT, -0.18, 0), arm * V(OUT + 0.3, -0.18, 0) },
			from = { 0 },
			move = function(_: number, s: any): CFrame
				local t = s.time % 9
				local sunk = if t < 0.4 then 0 elseif t < 5.2 then (t - 0.4) / 4.8 elseif t < 6 then 1 else 0
				local at = w.Move.spring(s.own, "at", sunk * 0.3, if t > 6 then 26 else 14, 0.22, s.dt)
				return CFrame.new(down * at)
			end,
		})
		local handle = Loft.make({
			{ -0.355, 0.07, 0.33, 0.33, OUT + 0.075, 0, 7 },
			{ -0.33, 0.085, 0.365, 0.365, OUT + 0.075, 0, 7 },
			{ -0.05, 0.085, 0.365, 0.365, OUT + 0.075, 0, 7 },
			{ -0.025, 0.07, 0.33, 0.33, OUT + 0.075, 0, 7 },
		}, { sides = 12, crisp = 40, colour = RED })
		Cut.split(handle, function(x, y, z)
			return if x < OUT + 0.1 then -0.1 else math.min(0.3 - math.abs(z), 0.022 - math.abs(y + 0.075))
		end, Colour.mix(RED, 0xFFFFFF, 0.55))
		w:Put(handle, {
			name = "lever",
			on = "arm",
			side = 1,
			bind = w.Bind.bone(lever.bones[1]),
			line = 0.034,
			thin = false,
			finish = "satin",
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(_, y)
					return -0.27 - y
				end),
			},
		})

		-- ── The dial ──
		local AT = -1.03
		local dial = Egg.make(w, { { at = V(OUT + 0.02, AT, 0), r = { 0.09, 0.3, 0.3 } } }, {
			colour = RED,
			sides = if w.far then 8 else 18,
			rings = if w.far then 4 else 8,
		})
		Cut.split(dial, function(x, y, z)
			local far = math.sqrt((y - AT) ^ 2 + z * z)
			return if x < OUT then -0.1 else 0.016 - math.abs(far - 0.262) - math.max(y - AT + z, 0) * 0.05
		end, Colour.mix(RED, 0xFFFFFF, 0.4))
		if not w.far then
			Cut.split(dial, function(x, y, z)
				if x < OUT then
					return -0.1
				end
				local far, way = math.sqrt((y - AT) ^ 2 + z * z), math.atan2(z, y - AT)
				local off = math.abs((way / (math.pi / 4) + 0.5) % 1 - 0.5) * (math.pi / 4) * far
				local wide = if math.abs((way / (math.pi / 2) + 0.5) % 1 - 0.5) < 0.2 then 0.02 else 0.012
				return math.min(wide - off, far - 0.16, 0.235 - far)
			end, w.ink)
		end
		w:Put(dial, {
			name = "dial",
			on = "arm",
			side = 1,
			bind = w.Bind.bone(index.rightelbow),
			line = 0.036,
			thin = false,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(_, y, z)
					return math.sqrt((y - AT - 0.05) ^ 2 + (z + 0.03) ^ 2) - 0.285
				end),
			},
		})
	end,
}
