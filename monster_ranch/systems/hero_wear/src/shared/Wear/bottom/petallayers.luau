--!native
--[[
	Petal Layers: three layers of round petals over each other, cream, peach and raspberry, eight petals in each; along the edge of
	a petal runs a line in the colour of the next layer. Below them a cream petticoat, raspberry bloomers with a cream edge, a golden
	star on each side behind, and cream stockings with raspberry rings: with a knee up no layer opens on a bare thigh. All places come from the shape sketch (build/tailor/ribbonvow/SKETCH.md).
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Ruffle = require(Build.Ruffle)
local Skirt = require(Build.Skirt)
local Star = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Star)

local INK = 0.034
local X = 0.32
local LOBES = 8

-- From above to below; each swells out only below the hem of the one above it.
local LAYERS = {
	{
		rows = {
			{ 2.02, 0.47, 0.44, 0.39 },
			{ 1.88, 0.58, 0.55, 0.51 },
			{ 1.7, 0.68, 0.65, 0.62 },
			{ 1.52, 0.735, 0.71, 0.69 },
			{ 1.42, 0.735, 0.71, 0.69 },
		},
		tuck = { { 1.47, 0.66, 0.635, 0.61 }, { 1.52, 0.55, 0.525, 0.5 } },
		from = 1,
	},
	{
		rows = {
			{ 1.6, 0.56, 0.535, 0.515 },
			{ 1.46, 0.63, 0.605, 0.585 },
			{ 1.36, 0.76, 0.73, 0.71 },
			{ 1.27, 0.86, 0.825, 0.805 },
			{ 1.19, 0.87, 0.835, 0.815 },
		},
		tuck = { { 1.24, 0.79, 0.755, 0.735 }, { 1.29, 0.68, 0.65, 0.63 } },
		from = 2,
	},
	{
		rows = {
			{ 1.38, 0.69, 0.66, 0.64 },
			{ 1.23, 0.755, 0.72, 0.7 },
			{ 1.13, 0.89, 0.85, 0.83 },
			{ 1.05, 0.98, 0.935, 0.915 },
			{ 0.98, 0.985, 0.94, 0.92 },
		},
		tuck = { { 1.03, 0.91, 0.865, 0.845 }, { 1.09, 0.8, 0.76, 0.74 } },
		from = 2,
	},
}

return {
	id = "petallayers",
	slot = "bottom",
	name = "Petal Layers",
	set = "ribbonvow",
	tier = 2,
	channels = { "second", "accent", "main", "metal" },
	seat = "own",
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local abs, max, min, clamp = math.abs, math.max, math.min, math.clamp
		local c = w.colours
		local berry, done = Lay.night(w, c.main)
		local colours = { c.second, c.accent, berry }
		local edges = { c.accent, berry, c.second }
		local hold, soft = Skirt.hang(w, nil, 0.3), w.Bind.soft
		-- Behind it goes with her legs a little more than hang alone: when she crouches the seat of the bloomers moves back.
		local function hang(x: number, y: number, z: number, out: { number }): number
			local count = hold(x, y, z, out)
			local legs = out[6] + out[8]
			if z > 0.08 and legs > 0 then
				local more = min(legs * (1 + 0.42 * soft(0.08, 0.36, z)), 0.95)
				local rest = (1 - more) / max(1 - legs, 1e-4)
				out[2] *= rest
				out[4] *= rest
				out[6] *= more / legs
				out[8] *= more / legs
			end
			return count
		end

		local above: any = nil
		for i, o in LAYERS do
			local own = table.clone(o) :: any
			own.colour, own.inside = colours[i], Lay.tone(if i == 3 then c.second else colours[i])
			own.lobes, own.half, own.round = LOBES, true, 0.55
			own.up, own.pull, own.per, own.far = 0.115, 0.075, 6, 3
			own.thick = 0.03
			if w.far then
				own.rows, own.tuck, own.from = { o.rows[1], o.rows[3], o.rows[5] }, { o.tuck[1] }, 1
			end
			local row = Ruffle.new(w, own)
			local over, low = above, o.rows[#o.rows][1]
			local seen = if i == 1 then 1.98 else LAYERS[i - 1].rows[5][1] + 0.1
			-- Half of a petal along the hem.
			local half = math.pi * (o.rows[5][2] + o.rows[5][3]) / 2 / LOBES
			local function outer(rule: any): any
				return function(_, y, _, _, _, _, p, q, h): number
					if p < 0.1 then
						return -1
					end
					local off = row.notch(q, h)
					return rule(off, p, y, q, h)
				end
			end
			-- One soft fold in the middle of each petal, the side a petal turns to its neighbour, what the layer above throws.
			Cut.split(
				row.shape,
				outer(function(off, p, y, q, h)
					local t = clamp((p - low) / (seen - low), 0, 1)
					local fold = 0.034 * (0.25 + 0.75 * t)
						- abs(half - abs(off) - 0.02 * t)
						- max(0.22 - t, 0) * 0.3
					local side = if off < 0 then 0.055 * (1 - t) + 0.02 - abs(off) else -1
					local thrown = if over then y - over.hem(q, h) + 0.075 else y - 1.925
					return max(fold, side, thrown)
				end),
				Lay.tone(colours[i])
			)
			-- The line along the edge.
			Cut.split(
				row.shape,
				outer(function(_, p)
					return low + (if w.far then 0.055 else 0.04) - p
				end),
				edges[i]
			)
			-- (The two lines are there from afar as well: all in one colour the petals would read as skin.)
			Cut.split(
				row.shape,
				outer(function(_, p)
					return if w.far then 0.013 - abs(p - low - 0.066) else 0.0095 - abs(p - low - 0.048)
				end),
				w.ink
			)
			-- Where two petals meet: from the notch up, getting thinner.
			Cut.split(
				row.shape,
				outer(function(off, p)
					local t = clamp((p - low) / (seen - low), 0, 1.2)
					return (if w.far then 0.034 else 0.024) * (1 - t * 0.85) - abs(off)
				end),
				w.ink
			)
			w:Put(row.shape, {
				name = "petals",
				thin = if w.far then false else 2.2,
				line = if w.far then 0.022 else INK,
				far = true,
				bind = hang,
				tones = false, -- (painted above: only those rules know where on the way around they are)
			})
			above = row
		end
		-- Inside, from the last layer up to the bloomers: nobody looks into black.
		local petticoat = Loft.make({
			{ 1.7, 0.42, 0.36, 0.36 },
			{ 1.34, 0.62, 0.59, 0.57 },
			{ 1.075, 0.82, 0.78, 0.76 },
		}, {
			sides = if w.far then 12 else 16,
			bottom = false,
			top = false,
			colour = Lay.tone(c.second),
		})
		if not w.far then
			-- Its gathers, and a raspberry line above its edge.
			Cut.split(petticoat, function(x, _, z)
				local t = math.atan2(x, -z) * 26 / (2 * math.pi)
				return 0.008 - abs(t - math.floor(t) - 0.5) * 0.15
			end, Lay.tone(Lay.tone(c.second)))
			Cut.split(petticoat, function(_, y)
				return 0.014 - abs(y - 1.15)
			end, berry)
		end
		w:Put(petticoat, { name = "petticoat", line = false, tones = false, bind = hang })

		-- ── The stockings: from the boots up into the bloomers ──
		local stocking = Loft.make(
			if w.far
				then { { 0.6, 0.2, 0.21, 0.22, X - 0.02 }, { 1.2, 0.25, 0.27, 0.27, X - 0.02 } }
				else {
					{ 0.6, 0.206, 0.216, 0.226, X - 0.018 },
					{ 0.78, 0.224, 0.24, 0.24, X - 0.015 },
					{ 0.95, 0.24, 0.256, 0.252, X - 0.013 },
					{ 1.2, 0.262, 0.276, 0.276, X - 0.02 },
				},
			{ sides = if w.far then 8 else 16, bottom = false, top = false, crisp = 80, colour = c.second }
		)
		for _, y in { 0.82, 0.93, 1.04 } do
			Cut.split(stocking, function(_, v)
				return (if w.far then 0.024 else 0.019) - abs(v - y)
			end, berry)
		end
		w:Put(stocking, {
			name = "stocking",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			far = true,
			line = if w.far then 0.02 else 0.03,
			thin = if w.far then false else nil,
			tones = false,
		})
		w:Cover(
			Field.pair(Field.column({ { 0.66, 0.29, 0.31, 0.31, X }, { 1.3, 0.32, 0.34, 0.34, X } }, 0.02))
		)

		-- ── The bloomers ──
		-- (Raspberry, a little deeper than the petals: in cream they looked like bare legs to whoever flies behind her.)
		local deep = w.Colour.mix(berry, w.ink, 0.14)
		local hips = Field.column({
			{ 1.36, 0.2, 0.2, 0.2 },
			{ 1.5, 0.42, 0.34, 0.35 },
			{ 1.66, 0.44, 0.365, 0.365 },
			{ 1.85, 0.42, 0.355, 0.35 },
			{ 1.99, 0.4, 0.33, 0.33 },
		}, 0.08)
		local leg = Field.column({
			{ 1.07, 0.285, 0.3, 0.3, X },
			{ 1.13, 0.27, 0.285, 0.285, X },
			{ 1.21, 0.255, 0.31, 0.31, X - 0.02 },
			{ 1.34, 0.25, 0.33, 0.325, X - 0.04 },
			{ 1.5, 0.235, 0.325, 0.315, X - 0.06 },
			{ 1.7, 0.21, 0.31, 0.295, X - 0.07 },
		}, 0.02)
		local legs = Field.both(0.02, Field.join(0.05, hips, leg), Field.plane(-1, 0, 0, -0.013))
		local shape = w.Skin.over(legs, { -0.06, 0.98, -0.5, 0.8, 2.05, 0.52 }, 0.15, { colour = deep })
		Lay.on(w, shape, function(_, y)
			return 0.034 - abs(y - 1.115)
		end, c.second, 0.02)
		if w.far then
			-- (Two lines of ink: from afar as well the seat reads as cloth, whatever its colour.)
			Cut.split(shape, function(_, y)
				return 0.02 - abs(y - 1.16)
			end, w.ink)
			Cut.split(shape, function(x, y, z)
				return if z < 0 then -0.3 else 0.02 - abs(y - 1.6 + 0.3 * x)
			end, w.ink)
		end
		local star = Cut.poly(Star.line(0.115))
		local function mark(x: number, y: number, z: number): number
			return if z < 0.1 then -0.3 else star(x - 0.23, y - 1.46)
		end
		Cut.split(shape, mark, c.metal)
		Cut.line(shape, mark, if w.far then 0.05 else 0.028, w.ink)
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = "half",
			-- (No ink where the petals lie on it: when she crouches the seat comes to their height.)
			line = if w.far
				then INK
				else function(_, y)
					return INK * (1 - soft(1.32, 1.42, y))
				end,
			thin = 1.4,
			far = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local a = math.atan2(x - X, -z)
					local fold = 0.04 * clamp((1.34 - y) / 0.2, 0, 1) - 0.27 * abs((a * 7 / 6.2832) % 1 - 0.5)
					return max(if y > 1.14 then fold else -1, 0.08 - x, min(y - 1.4, 0.05))
				end,
			},
		})
		w:Cover(
			Field.pair(Field.column({ { 1.08, 0.4, 0.42, 0.42, X }, { 1.75, 0.42, 0.44, 0.44, X } }, 0.02))
		)
		-- (Wide at the hips: what stayed of the blue shorts there came through the petals when she moved.)
		w:Cover(function(x, y, z)
			return if y < 1.2 or y > 2.04 then 1 else (math.sqrt((x / 0.74) ^ 2 + (z / 0.6) ^ 2) - 1) * 0.6
		end)
		done()
	end,
}
