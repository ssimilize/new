--!native
-- Comet Plate: the hull of a small robot knight. A broad cream chest with a round light in it, plum below the arms, a dark
-- waist one can bend in, a cap on each shoulder. All places are read off the sheet (tools/cells.py cometunit grid 3.4 0).
local Arm = require(script.Parent.Parent.Parent.Build.Arm)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Mech = require(script.Parent.Parent.Parent.Build.Mech)
local Plate = require(script.Parent.Parent.Parent.Build.Plate)

local INK = 0.034

return {
	id = "cometplate",
	slot = "top",
	name = "Comet Plate",
	set = "cometunit",
	tier = 4,
	channels = { "main", "second", "accent", "metal", "glow" },
	make = function(w)
		local Cut, Loft, Field, Colour = w.Cut, w.Loft, w.Field, w.Colour
		local paint, done = Mech.paint(w)
		local abs, min, max = math.abs, math.min, math.max

		local arm = Arm.make(w, {
			trunk = {
				{ 1.98, 0.34, 0.33, 0.3 },
				{ 2.14, 0.34, 0.34, 0.3 },
				{ 2.28, 0.365, 0.4, 0.31 },
				{ 2.4, 0.425, 0.48, 0.335 },
				{ 2.55, 0.465, 0.545, 0.36 },
				{ 2.72, 0.475, 0.56, 0.37 },
				{ 2.88, 0.455, 0.51, 0.375 },
				{ 2.98, 0.4, 0.44, 0.36 },
				{ 3.05, 0.3, 0.33, 0.31 },
				{ 3.1, 0.255, 0.28, 0.27 },
				{ 3.14, 0.25, 0.27, 0.26 },
			},
			long = 0.72,
			r = 0.225,
			r2 = 0.205,
		})
		-- The forms that lie on the trunk, once as rows for the net and once as fields: their line is painted on what is below.
		local collarRows = {
			{ 2.93, 0.33, 0.4, 0.34 },
			{ 2.96, 0.345, 0.42, 0.355 },
			{ 3.08, 0.32, 0.385, 0.335 },
			{ 3.165, 0.305, 0.35, 0.325 },
			{ 3.185, 0.285, 0.325, 0.305 },
			{ 3.12, 0.265, 0.3, 0.285 },
		}
		local capRows = {
			{ 2.67, 0.17, 0.23, 0.23, 0.655 },
			{ 2.645, 0.222, 0.29, 0.285, 0.655 },
			{ 2.69, 0.246, 0.315, 0.31, 0.655 },
			{ 2.8, 0.25, 0.32, 0.315, 0.652 },
			{ 2.9, 0.234, 0.297, 0.292, 0.643 },
			{ 2.985, 0.185, 0.238, 0.233, 0.628 },
			{ 3.035, 0.108, 0.145, 0.14, 0.61 },
			{ 3.055, 0, 0, 0, 0.6 },
		}
		local onTrunk = Field.join(
			0,
			Field.column({ collarRows[2], collarRows[3], collarRows[4] }, 0.01),
			Field.pair(
				Field.column({ capRows[2], capRows[3], capRows[4], capRows[5], capRows[6], capRows[7] }, 0.02)
			)
		)
		local body = w.Skin.over(
			arm.form,
			{ -1.2, 1.93, -0.65, 1.2, 3.17, 0.6 },
			0.14,
			{ colour = paint.deep }
		)

		-- ── The trunk: dark waist, cream chest, a cream plate on the back ──
		local function trunk(rule: (number, number, number) -> number): any
			return function(x, y, z)
				return if arm.hole(x, y, z) < 0.01 then -0.3 else rule(abs(x), y, z)
			end
		end
		Lay.on(
			w,
			body,
			trunk(function(_, y)
				return 2.33 - y
			end),
			paint.joint,
			INK
		)
		local belly = Cut.poly({
			{ -0.24, 2.6 },
			{ 0.24, 2.6 },
			{ 0.225, 2.4 },
			{ 0.135, 2.175 },
			{ -0.135, 2.175 },
			{ -0.225, 2.4 },
		})
		Lay.on(
			w,
			body,
			trunk(function(x, y, z)
				return if z > 0 then -0.3 else belly(x, y)
			end),
			paint.plate,
			INK
		)
		local half = Cut.poly({
			{ -0.3, 3.4 },
			{ 0.6, 3.4 },
			{ 0.52, 2.95 },
			{ 0.44, 2.74 },
			{ 0.415, 2.52 },
			{ 0.33, 2.42 },
			{ 0.2, 2.45 },
			{ -0.3, 2.45 },
		})
		local chest = trunk(function(x, y, z)
			return min(half(x, y), 0.06 - z)
		end)
		Lay.on(w, body, chest, paint.plate, INK)
		if not w.far then
			-- The seam of the chest: from the shoulder down, then in to the light.
			local function to(u: number, y: number, ax: number, ay: number, bx: number, by: number): number
				local dx, dy = bx - ax, by - ay
				local t = math.clamp(((u - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0, 1)
				return math.sqrt((u - ax - dx * t) ^ 2 + (y - ay - dy * t) ^ 2)
			end
			Cut.split(
				body,
				trunk(function(x, y, z)
					return if z > -0.1
						then -0.3
						else 0.0085 - min(
							to(x, y, 0.39, 2.95, 0.335, 2.77),
							to(x, y, 0.335, 2.77, 0.22, 2.72)
						)
				end),
				w.ink
			)
		end
		local shield = Cut.poly({
			{ -0.21, 3.06 },
			{ 0.21, 3.06 },
			{ 0.36, 2.93 },
			{ 0.365, 2.77 },
			{ 0.17, 2.6 },
			{ -0.17, 2.6 },
			{ -0.365, 2.77 },
			{ -0.36, 2.93 },
		})
		Lay.on(
			w,
			body,
			trunk(function(x, y, z)
				return if z < 0 then -0.3 else shield(x, y)
			end),
			paint.plate,
			INK
		)
		-- (Below a pair of jets this lies under their mount.)
		local spine, stripe = Mech.box(0, 2.55, 0.165, 0.36, 0.06), Mech.box(0, 2.54, 0.072, 0.29, 0.005)
		Lay.on(
			w,
			body,
			trunk(function(x, y, z)
				return if z < 0 then -0.3 else spine(x, y)
			end),
			paint.deep,
			INK
		)
		Cut.split(
			body,
			trunk(function(x, y, z)
				return if z < 0 then -0.3 else stripe(x, y)
			end),
			paint.stripe
		)

		-- ── The arms: dark cloth ──
		Cut.split(body, function(x, y, z)
			return -arm.hole(x, y, z)
		end, paint.joint)
		if not w.far then
			-- A small plate at the outer side of the elbow; the big forearm hides half of it.
			local small = Mech.box(0.09, 0.44, 0.085, 0.1, 0.03)
			Lay.on(w, body, function(x, y, z)
				local down, p = arm.down(x, y, z)
				return if arm.hole(x, y, z) > 0 or p.X < 0 then -0.3 else small(p.Z, down)
			end, paint.plate, 0.026)
		end
		Cut.line(body, arm.hole, INK, w.ink)
		Cut.split(body, function(x, y, z)
			return if z > 0 then -0.3 else 0.24 + INK - math.sqrt(x * x + (y - 2.64) ^ 2)
		end, w.ink)
		if not w.far then
			Cut.split(body, function(x, y, z)
				return INK / 2 - abs(onTrunk(x, y, z) - INK / 2)
			end, w.ink)
		end
		local chestShade = Lay.shade(chest)
		w:Put(body, {
			name = "hull",
			line = INK,
			thin = 1.3,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local hole = arm.hole(x, y, z)
					if hole < 0 then
						local down, p = arm.down(x, y, z)
						return max(0.31 - down, -p.X - 0.1)
					end
					local inside = chest(x, y, z)
					if inside > 0 then
						-- Along its lower edge, as the sheet has it, and below the caps.
						return max(
							-chest(x, y - 0.06, z) - (if abs(x) < 0.2 then 0.2 else 0),
							abs(x) - 0.395 + 0.12 * (3 - y)
						)
					end
					return max(chestShade(x, y, z), 0.05 - hole, if y < 2.33 then y - 2.27 else 2.39 - y)
				end,
			},
		})
		w:Cover(function(x, y, z)
			return max(arm.form(x, y, z) - 0.07, y - 3.12)
		end)

		-- ── The collar ──
		local collar = Loft.make(collarRows, {
			sides = if w.far then 9 else 22,
			bottom = false,
			top = false,
			crisp = 100,
			colour = paint.deep,
			lift = function(degrees, row)
				return (if row > 2 then -0.035 else -0.02) * math.cos(math.rad(degrees))
			end,
		})
		w:Put(collar, {
			name = "collar",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return max(y - 3.11 - 0.07 * z, -0.16 - x)
				end,
			},
		})

		-- ── A cap on each shoulder ──
		local index = w.Figure.INDEX
		local caps = Loft.make(capRows, {
			sides = if w.far then 9 else 20,
			top = false,
			crisp = 100,
			colour = paint.plate,
		})
		local function band(x: number, y: number): number
			return 0.047 - abs(y - 2.8 - 0.3 * (x - 0.66)) * 0.95
		end
		Cut.split(caps, function(x, y)
			return band(abs(x), y)
		end, paint.stripe)
		-- Its underside.
		Cut.split(caps, function(x, y, z)
			return if y > 2.69
				then -0.3
				else 0.2 * (0.97 - math.sqrt(((abs(x) - 0.655) / 0.222) ^ 2 + (z / 0.288) ^ 2))
		end, Lay.tone(paint.joint))
		w:Put(caps, {
			name = "cap",
			pair = true,
			line = INK,
			bind = Plate.on(index.waist, index.rightshoulder, index.leftshoulder, 0.3),
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return max(2.7 - y + 0.1 * (0.66 - x), 0.46 - x + 0.1 * (y - 2.8) - 0.1 * abs(z))
				end,
			},
		})

		-- ── The light in the chest ──
		local out = CFrame.new(0, 0.54, if w.far then -0.49 else -0.42) * CFrame.Angles(math.rad(-90), 0, 0)
		local rim = Colour.mix(paint.steel, w.ink, 0.62)
		local ring = Loft.make(
			{ { -0.05, 0.235 }, { 0.09, 0.24 }, { 0.14, 0.222 }, { 0.15, 0.183 }, { 0.11, 0.168 } },
			{
				sides = if w.far then 9 else 24,
				bottom = false,
				top = false,
				crisp = 60,
				colour = { paint.steel, paint.steel, paint.steel, rim },
			}
		)
		Cut.split(ring, function(x, y, z)
			return if y < 0.08 then -0.3 else 0.2 - math.sqrt(x * x + z * z)
		end, rim)
		w:Put(ring, {
			name = "ring",
			thin = if w.far then false else 1,
			on = "waist",
			at = out,
			bind = "waist",
			-- (None at its inner edge, it would lie over the light.)
			line = if w.far
				then INK
				else function(x, _, z)
					return if x * x + z * z < 0.04 then 0.002 else INK
				end,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = function(x, y)
					return -0.12 - x - 0.7 * (y - 2.64)
				end,
			},
		})
		w:Put(
			Loft.make({ { 0.1, 0.176 }, { 0.16, 0.168 }, { 0.22, 0.125 }, { 0.25, 0.065 }, { 0.258, 0 } }, {
				sides = if w.far then 8 else 20,
				bottom = false,
				top = false,
				crisp = 100,
				colour = function(row)
					return Colour.mix(paint.light, 0xFFFFFF, if row > 2 then 0.22 else 0)
				end,
			}),
			{
				thin = if w.far then false else 1,
				name = "core",
				on = "waist",
				at = out,
				bind = "waist",
				finish = "glow",
				far = true,
			}
		)
		done()
	end,
}
