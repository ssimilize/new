--!native
-- Purring Hoodie: much too large and very soft; a cat sleeps on its front, and its pocket is warm.
-- All places are read off the sheet (tools/cells.py streamcat grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)

local INK = 0.034

return {
	id = "purrhoodie",
	slot = "top",
	name = "Purring Hoodie",
	set = "streamcat",
	tier = 3,
	channels = { "main", "metal", "second" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local cloth, dark, white = c.main, c.metal, c.second

		-- ── The body: wide, gathered above a knitted band ──
		local rows = {
			{ 1.5, 0.53, 0.55, 0.48 },
			{ 1.385, 0.6, 0.63, 0.53 },
			{ 1.375, 0.635, 0.68, 0.57 },
			{ 1.41, 0.648, 0.695, 0.585 },
			{ 1.56, 0.642, 0.69, 0.58 },
			{ 1.61, 0.63, 0.675, 0.575 },
			{ 1.7, 0.67, 0.735, 0.63 },
			{ 1.85, 0.685, 0.765, 0.65 },
			{ 2.05, 0.63, 0.715, 0.59 },
			{ 2.4, 0.53, 0.615, 0.49 },
			{ 2.65, 0.47, 0.54, 0.43 },
			{ 2.84, 0.42, 0.45, 0.39 },
			{ 2.97, 0.32, 0.32, 0.33 },
		}
		local body = Loft.make(rows, {
			sides = if w.far then 18 else 32,
			bottom = false,
			top = false,
			crisp = 60,
			colour = {
				Lay.tone(cloth),
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
			},
		})
		-- The pocket: straight above, its sides run out and turn in at the band.
		local bag = Cut.poly({
			{ -0.33, 2.035 },
			{ 0.33, 2.035 },
			{ 0.375, 2.0 },
			{ 0.49, 1.76 },
			{ 0.485, 1.69 },
			{ 0.455, 1.55 },
			{ -0.455, 1.55 },
			{ -0.485, 1.69 },
			{ -0.49, 1.76 },
			{ -0.375, 2.0 },
		})
		Cut.line(body, function(x, y, z)
			return if z < 0 and y > 1.6 then bag(x, y) else 0.4
		end, INK * 0.8, w.ink)
		-- The cat: two closed eyes, a small mouth.
		local face = Cut.strokes({
			Lay.arc(-0.228, 2.38, 0.235, 0.075, 0.032, 0.022),
			Lay.arc(0.228, 2.38, 0.235, 0.075, 0.032, 0.022),
			Lay.arc(0, 2.275, 0.13, 0.058, 0.029, 0.024),
		})
		Cut.split(body, function(x, y, z)
			return if z < 0 then face(x, y, 0) else -0.4
		end, dark)
		-- Where her arms hang down lies a line, as around an armhole.
		local function side(x: number, y: number, z: number): number
			local down = math.max(2.65 - y, -0.2)
			return math.abs(x) - 0.435 - (if z < 0 then 0.125 else 0.2) * down
		end
		if not w.far then
			Cut.line(body, function(x, y, z)
				return if y > 1.62 and y < 2.95 then side(x, y, z) else 0.4
			end, INK, w.ink)
		end
		w:Put(body, {
			name = "hoodie",
			bind = Skirt.close(w),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- Along the band, under her arms, and what the hood throws on it.
					local low = math.min(1.725 + 0.03 * math.cos(x * 5) - y, y - 1.585)
					local pit = math.min(side(x, y, z), y - 1.585)
					return math.max(low, pit, y - 2.72)
				end,
			},
		})
		local under = {}
		for n = 3, #rows do
			under[n - 2] = rows[n]
		end
		w:Cover(Field.grow(Field.column(under, 0.02), 0.07))

		-- ── The sleeves: pieces of their own, so that she may lift her arms; the cuff turns in ──
		local wrist = -w.M.upper - w.M.fore
		local sleeve = Loft.make({
			{ wrist - 0.02, 0.16, 0.18, 0.18 },
			{ wrist - 0.145, 0.19, 0.225, 0.225 },
			{ wrist - 0.155, 0.215, 0.255, 0.255 },
			{ wrist - 0.12, 0.23, 0.275, 0.275 },
			{ wrist + 0.06, 0.235, 0.285, 0.285 },
			{ wrist + 0.1, 0.23, 0.28, 0.28 },
			{ wrist + 0.17, 0.315, 0.375, 0.375 },
			{ wrist + 0.32, 0.335, 0.405, 0.4 },
			{ -0.6, 0.3, 0.355, 0.35 },
			{ -0.3, 0.262, 0.295, 0.29 },
			{ -0.05, 0.225, 0.245, 0.24 },
			{ 0.08, 0.18, 0.2, 0.2 },
			{ 0.17, 0.08, 0.1, 0.1 },
		}, {
			sides = if w.far then 12 else 20,
			bottom = false,
			crisp = 60,
			colour = {
				Lay.tone(cloth),
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
				cloth,
			},
		})
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y, z)
					local fold = math.min(wrist + 0.29 + 0.12 * -x - 0.3 * z * z - y, y - wrist - 0.085)
					return math.max(fold, math.min(-x - 0.1, wrist + 0.085 - y))
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, wrist, 0 }, 0.31, 0.24),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── The hood: a thick roll around her neck, open in front, its bag hangs down behind ──
		local half = Field.join(
			0.09,
			Field.rod({ -0.03, 2.8, -0.52 }, { 0.32, 2.99, -0.46 }, 0.03, 0.145),
			Field.rod({ 0.32, 2.99, -0.46 }, { 0.585, 2.95, -0.04 }, 0.145, 0.19),
			Field.rod({ 0.585, 2.95, -0.04 }, { 0.47, 2.87, 0.42 }, 0.19, 0.21),
			Field.rod({ 0.47, 2.87, 0.42 }, { 0, 2.74, 0.6 }, 0.21, 0.24)
		)
		local sack = Field.column({
			{ 2.27, 0.1, 0.12, 0.12, 0, 0.5 },
			{ 2.36, 0.27, 0.2, 0.2, 0, 0.52 },
			{ 2.52, 0.45, 0.26, 0.26, 0, 0.53 },
			{ 2.7, 0.58, 0.28, 0.29, 0, 0.5 },
			{ 2.85, 0.6, 0.26, 0.28, 0, 0.46 },
		}, 0.05)
		local bag2 = Field.join(0.1, Field.join(0.1, half, Field.flip(half)), sack)
		-- In front the two ends meet in a sharp corner, nothing fills it.
		local ends = Field.join(0.025, half, Field.flip(half))
		local function hood(x: number, y: number, z: number): number
			return if z < -0.3 then ends(x, y, z) else bag2(x, y, z)
		end
		local roll = w.Skin.over(hood, { -0.95, 2.1, -0.78, 0.95, 3.32, 1.0 }, 0.14, { colour = cloth })
		-- What one sees in it from above lies in the shade.
		Cut.split(roll, function(x, y, z)
			local r = math.sqrt((x / 0.5) ^ 2 + ((z - 0.06) / 0.44) ^ 2)
			return if z > -0.2 then math.min((0.93 - r) * 0.45, y - 2.7) else -0.4
		end, Lay.tone(Lay.tone(cloth)))
		w:Put(roll, {
			name = "hood",
			thin = 1.7,
			bind = "waist",
			-- Where its two ends meet there is no line below the corner.
			line = function(x, y, z)
				return if z < -0.3 and y < 2.87
					then INK * math.clamp((math.abs(x) - 0.07) / 0.14, 0, 1)
					else INK
			end,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local side = math.abs(x)
					local front = if z < 0
						then 2.9 + 0.02 * math.cos(x * 6) - 0.32 * math.max(0, side - 0.42) - y
						else -1
					local back = if z >= 0
						then 2.84 - 0.3 * math.max(0, z - 0.1) - 0.12 * (1 - (x / 0.7) ^ 2) - y
						else -1
					return math.max(front, back)
				end,
			},
		})
		w:Cover(function(x, y, z)
			return math.max(hood(x, y, z) - 0.04, 0.3 - math.abs(x))
		end)

		-- ── The strings ──
		local string = Loft.make({
			{ 2.49, 0.022, 0.022, 0.022, 0.235, -0.575 },
			{ 2.5, 0.042, 0.042, 0.042, 0.235, -0.575 },
			{ 2.62, 0.046, 0.046, 0.046, 0.232, -0.575 },
			{ 2.8, 0.046, 0.046, 0.046, 0.222, -0.57 },
			{ 2.89, 0.042, 0.042, 0.042, 0.215, -0.56 },
			{ 2.905, 0.02, 0.02, 0.02, 0.215, -0.55 },
		}, { sides = 6, colour = white, crisp = 60 })
		w:Put(
			string,
			{ name = "string", pair = true, bind = "waist", line = 0.03, tones = false, far = false }
		)
	end,
}
