--!native
--[[
	Small Step Suit: a white space suit, stuffed like a pillow, a thick orange ring at the neck and at each elbow, and a panel
	with three large buttons. Nobody has ever found out what the green one does.
	Measured on the sheet (tools/cells.py firstcheese grid).
]]
local HeroWings = game:GetService("ReplicatedStorage").Systems.HeroWings
local Egg = require(script.Parent.Parent.Parent.Build.Egg)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Puff = require(HeroWings.Build.Puff)
local Sleeve = require(script.Parent.Parent.Parent.Build.Sleeve)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local V = Vector3.new

local INK = 0.036
-- (Traffic lights look the same everywhere.)
local STOP, GO = 0xE8403A, 0x6CCB4A
local SLEEVE = {
	{ -0.86, 0.2, 0.26, 0.26 },
	{ -0.79, 0.225, 0.3, 0.3 },
	{ -0.775, 0.265, 0.345, 0.345 },
	{ -0.72, 0.285, 0.37, 0.37 },
	{ -0.55, 0.285, 0.37, 0.37 },
	{ -0.49, 0.265, 0.34, 0.34 },
	{ -0.475, 0.235, 0.3, 0.295 },
	{ -0.25, 0.24, 0.32, 0.31 },
	{ -0.04, 0.22, 0.285, 0.275 },
	{ 0.09, 0.165, 0.205, 0.2 },
	{ 0.17, 0.07, 0.09, 0.09 },
}

return {
	id = "smallstep",
	slot = "top",
	name = "Small Step Suit",
	set = "firstcheese",
	tier = 4,
	channels = { "main", "accent", "glow", "metal" },
	make = function(w)
		local Field, Cut, Loft, Colour = w.Field, w.Cut, w.Loft, w.Colour
		local c = w.colours
		local white, orange = c.main, c.accent

		-- ── The body ──
		local rows = {
			{ 1.7, 0.4, 0.34, 0.34 },
			{ 1.76, 0.53, 0.45, 0.44 },
			{ 1.86, 0.6, 0.57, 0.54 },
			{ 1.98, 0.635, 0.62, 0.585 },
			{ 2.2, 0.645, 0.625, 0.59 },
			{ 2.5, 0.62, 0.57, 0.56 },
			{ 2.72, 0.57, 0.5, 0.5 },
			{ 2.88, 0.47, 0.43, 0.43 },
			{ 2.96, 0.4, 0.38, 0.38 },
		}
		local body = Loft.make(rows, {
			sides = if w.far then 14 else 26,
			bottom = false,
			top = false,
			crisp = 100,
			colour = white,
		})
		-- The strap of the pack comes round the waist and ends beside the arms.
		Lay.on(w, body, function(x, y, z)
			return math.min(0.055 - math.abs(y - 1.99), math.abs(x) - 0.47 + math.max(z, 0) * 0.2)
		end, orange, 0.026)
		Sleeve.line(w, body, SLEEVE)
		w:Put(body, {
			name = "suit",
			bind = Torso.bind(w),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local belly = 1.7 + 0.35 * x * x - y
					-- Under the panel, and beside the arms.
					local panel = if z < 0
						then math.min(0.62 - math.abs(x), 0.06 - math.abs(y - 1.985))
						else -0.3
					return math.max(belly, panel, y - 2.72, -x - 0.5)
				end,
			},
		})
		local under = {}
		for n = 2, #rows do
			under[n - 1] = rows[n]
		end
		w:Cover(Field.grow(Field.column(under, 0.02), 0.07))

		-- ── The ring at the neck: it lies lower in front ──
		local ring = Loft.make({
			{ 0.0, 0.5, 0.45, 0.42 },
			{ -0.13, 0.6, 0.55, 0.46 },
			{ -0.115, 0.69, 0.635, 0.52 },
			{ -0.045, 0.735, 0.68, 0.55 },
			{ 0.045, 0.735, 0.68, 0.55 },
			{ 0.115, 0.69, 0.635, 0.52 },
			{ 0.13, 0.58, 0.52, 0.44 },
			{ 0.06, 0.45, 0.4, 0.37 },
		}, { sides = if w.far then 14 else 26, bottom = false, top = false, crisp = 100, colour = orange })
		local tilt = CFrame.new(0, 2.935, 0) * CFrame.Angles(math.rad(-6), 0, 0)
		local level = tilt:Inverse()
		w:Put(Puff.at(ring, tilt), {
			name = "ring",
			bind = Torso.bind(w),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local p = level * V(x, y, z)
					return math.max(-0.045 - p.Y, -x - 0.58)
				end,
			},
		})

		-- Under the ring the suit goes on up to the chin: no skin shows below the helmet.
		w:Put(
			Loft.make({
				{ 2.9, 0.42, 0.38, 0.36 },
				{ 3.05, 0.44, 0.39, 0.37 },
				{ 3.17, 0.42, 0.35, 0.36 },
				{ 3.23, 0.34, 0.27, 0.31 },
			}, { sides = if w.far then 8 else 16, bottom = false, top = false, crisp = 100, colour = white }),
			{
				name = "neck",
				bind = Torso.bind(w),
				line = false,
				tones = {
					tint = Lay.tone,
					drawn = function(_, y)
						return y - 3.03
					end,
				},
			}
		)

		-- ── The panel ──
		local FRONT = -0.6
		local panel = Loft.make({
			{ 2.05, 0.55, 0.12, 0.1, 0, FRONT, 9 },
			{ 2.065, 0.605, 0.155, 0.13, 0, FRONT, 9 },
			{ 2.11, 0.645, 0.17, 0.14, 0, FRONT, 9 },
			{ 2.69, 0.645, 0.17, 0.14, 0, FRONT, 9 },
			{ 2.735, 0.605, 0.155, 0.13, 0, FRONT, 9 },
			{ 2.755, 0.55, 0.12, 0.1, 0, FRONT, 9 },
		}, { sides = if w.far then 8 else 16, crisp = 50, colour = white })
		local function face(x: number, y: number, z: number): number
			if z > FRONT - 0.1 then
				return -0.3
			end
			local a, b = math.abs(x) - 0.46, math.abs(y - 2.42) - 0.16
			return 0.12 - math.sqrt(math.max(a, 0) ^ 2 + math.max(b, 0) ^ 2) - math.min(math.max(a, b), 0)
		end
		if not w.far then
			-- The edge of the plate: a thin grey line, as drawn.
			Cut.line(panel, face, 0.018, Colour.mix(Lay.tone(white), w.ink, 0.4))
		end
		for _, x in { 0.38, 0, -0.38 } do
			-- (The ring round each lamp is painted: seen from the front no hull shows behind a dome.)
			Cut.split(panel, function(a, y, z)
				return if z > FRONT - 0.1 then -0.1 else 0.205 - math.sqrt((a - x) ^ 2 + (y - 2.41) ^ 2)
			end, w.ink)
		end
		w:Put(panel, {
			name = "panel",
			bind = Torso.bind(w),
			line = 0.034,
			thin = false,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return math.max(2.16 - y, -x - 0.6, z - FRONT + 0.06)
				end,
			},
		})
		local lamps = { { 0.38, STOP }, { 0, c.glow }, { -0.38, GO } }
		for _, lamp in lamps do
			local x = lamp[1]
			local dome = Egg.make(w, { { at = V(x, 2.41, FRONT - 0.16), r = { 0.168, 0.168, 0.12 } } }, {
				colour = lamp[2],
				sides = if w.far then 7 else 14,
				rings = if w.far then 4 else 7,
			})
			Cut.split(dome, function(a, b, z)
				return if z > FRONT - 0.17
					then -0.1
					else 0.034 - math.sqrt((a - x - 0.05) ^ 2 + ((b - 2.475) * 1.4) ^ 2)
			end, Colour.mix(lamp[2], 0xFFFFFF, 0.72))
			w:Put(dome, {
				name = "lamp",
				bind = Torso.bind(w),
				line = 0.028,
				thin = false,
				finish = "satin",
				far = true,
				tones = {
					tint = Lay.tone,
					drawn = function(a: number, b: number): number
						return math.sqrt((a - x - 0.03) ^ 2 + (b - 2.45) ^ 2) - 0.15
					end,
				},
			})
		end

		-- ── The sleeves with their rings ──
		local sleeve = Loft.make(
			SLEEVE,
			{ sides = if w.far then 9 else 18, bottom = false, crisp = 100, colour = white }
		)
		Lay.on(w, sleeve, function(_, y)
			return 0.15 - math.abs(y + 0.632)
		end, orange, 0.03)
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y)
					return math.max(-x - 0.14, 0.05 - math.abs(y + 0.76), 0.03 - math.abs(y + 0.455))
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, -0.95, 0 }, 0.31, 0.27),
					w.Figure.bind("rightshoulder")
				)
			)
		)
	end,
}
