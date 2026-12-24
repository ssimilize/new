--!native
-- Swapped Legs: soft trousers sewn from two pairs: mint in front and rose behind on one side, the other way round on the other.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Stitch = require(script.Parent.Parent.Parent.Build.Stitch)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)

local INK = 0.036

return {
	id = "swappedlegs",
	slot = "bottom",
	name = "Swapped Legs",
	set = "stitches",
	tier = 2,
	channels = { "main", "second", "glow" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local rose, mint = c.main, c.second
		local thread = w.Colour.mix(c.glow, 0xFFFFFF, 0.78)
		local LEG = {
			{ 0.55, 0.2, 0.26, 0.34, 0.37 },
			{ 0.665, 0.29, 0.36, 0.45, 0.375 },
			{ 0.75, 0.335, 0.42, 0.56, 0.385 },
			{ 0.87, 0.345, 0.435, 0.59, 0.39 },
			{ 0.99, 0.32, 0.42, 0.55, 0.375 },
			{ 1.09, 0.305, 0.425, 0.49, 0.36 },
			{ 1.24, 0.32, 0.45, 0.475, 0.35 },
			{ 1.45, 0.32, 0.45, 0.46, 0.335 },
			{ 1.65, 0.25, 0.36, 0.4, 0.32 },
		}
		-- ── The seat between them ──
		local hips = Loft.make({
			{ 1.12, 0.3, 0.28, 0.3 },
			{ 1.2, 0.56, 0.41, 0.47 },
			{ 1.45, 0.64, 0.48, 0.54 },
			{ 1.75, 0.61, 0.47, 0.52 },
			{ 1.98, 0.48, 0.42, 0.44 },
		}, { sides = if w.far then 10 else 20, top = false, crisp = 80, colour = mint })
		Cut.split(hips, function(x, _, z)
			return if z > 0.16 then math.min(x, z - 0.16) else (if x < 0 then -x else math.max(-x, z - 0.16))
		end, rose)
		Stitch.seam(w, hips, function(x)
			return x
		end)
		w:Put(hips, {
			name = "trousers",
			bind = Torso.bind(w),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(_: number, y: number): number
					return y - 1.7
				end,
			},
		})
		w:Cover(
			Field.grow(
				Field.column(
					{ { 1.15, 0.62, 0.44, 0.48 }, { 1.45, 0.62, 0.46, 0.5 }, { 2.05, 0.52, 0.44, 0.46 } },
					0.02
				),
				0.08
			)
		)

		-- ── The legs ──
		for side = 1, -1, -2 do
			local front, back = mint, rose
			if side < 0 then
				front, back = rose, mint
			end
			-- (Each is cut where it stands, not mirrored: they differ.)
			local rows = {}
			for n, row in LEG do
				rows[n] = table.clone(row)
				rows[n][5] = (row[5] - 0.025) * side
			end
			local tube = Loft.make(rows, {
				sides = if w.far then 10 else 22,
				bottom = false,
				top = false,
				crisp = 80,
				colour = front,
			})
			local function seam(_: number, _: number, z: number): number
				return z - 0.16
			end
			Cut.split(tube, seam, back)
			Stitch.seam(w, tube, seam)
			Stitch.paint(
				w,
				tube,
				{ { 0.16, 0.82, 3 }, { 0.16, 1.0, -4, 0.1, 0.04 } },
				thread,
				function(x, y, z)
					if x * side < 0.4 then
						return nil, nil
					end
					return z, y
				end
			)
			-- A patch where one sits: under the bag of the set, on show below a short top.
			local px, py = if side > 0 then 0.4 else -0.37, if side > 0 then 1.42 else 1.47
			local function square(x: number, y: number, z: number): number
				if z < 0.05 then
					return -0.3
				end
				local lean = 0.12 * side
				local u, v = x - px + (y - py) * lean, y - py - (x - px) * lean
				return math.min(0.17 - math.abs(u), 0.13 - math.abs(v))
			end
			-- (Its ink stays from far away: it says that this is cloth.)
			local edge = if w.far then 0.022 else 0.014
			Cut.split(tube, function(x, y, z)
				return square(x, y, z) + edge
			end, w.ink)
			Cut.split(tube, function(x, y, z)
				return square(x, y, z) - edge
			end, front)
			Stitch.paint(
				w,
				tube,
				{
					{ px - 0.17, py + 0.02, 0, 0.055, 0.024 },
					{ px + 0.17, py - 0.02, 0, 0.055, 0.024 },
					{ px, py + 0.13, 90, 0.05, 0.024 },
					{ px, py - 0.13, 90, 0.05, 0.024 },
				},
				thread,
				function(x, y, z)
					if z < 0.05 then
						return nil, nil
					end
					return x, y
				end,
				0.018
			)
			if side < 0 then
				Stitch.paint(w, tube, { { -0.5, 1.22, 78, 0.1, 0.045 } }, thread)
			end
			if not w.far then
				-- The fold where the leg begins.
				local fold = Cut.strokes({ Lay.arc(0.2 * side, 1.21, 0.42, 0.035, 0.03, 0.006) })
				Cut.split(tube, function(x, y, z)
					return if z < 0 then fold(x, y, 0) else -0.1
				end, w.ink)
			end
			w:Put(tube, {
				name = "leg",
				bind = w.Bind.limb("leg", side, 0.5),
				line = INK,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						-- (Asked in her own space: x runs through both legs.)
						local a = math.abs(x)
						local bow = 0.03 * math.cos(math.atan2(a - 0.385, -z) * 3)
						return math.max(0.76 - bow - y, 0.12 - a + 0.3 * math.abs(y - 0.9), -x - 0.66)
					end,
				},
			})
		end
		w:Cover(
			Field.pair(
				Field.grow(
					Field.column({ { 0.6, 0.27, 0.34, 0.42, 0.35 }, LEG[4], LEG[6], LEG[8] }, 0.02),
					0.06
				)
			)
		)
	end,
}
