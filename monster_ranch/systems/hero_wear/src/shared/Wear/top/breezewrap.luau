--!native
-- Breeze Wrap: a white wrap without sleeves over a pine green undersuit, mint borders, and a sash whose ends play in the wind.
-- All places are read off the sheet (tools/cells.py paperwind <view>:<areas>).
local Arm = require(script.Parent.Parent.Parent.Build.Arm)
local Hem = require(script.Parent.Parent.Parent.Build.Hem)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Ribbon = require(script.Parent.Parent.Parent.Build.Ribbon)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local V = Vector3.new

local INK = 0.034

return {
	id = "breezewrap",
	slot = "top",
	name = "Breeze Wrap",
	set = "paperwind",
	tier = 3,
	channels = { "main", "second", "tip" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local white, pine, mint = c.main, c.second, c.tip

		local arm = Arm.make(w, {
			trunk = {
				{ 2.0, 0.42, 0.36, 0.3 },
				{ 2.24, 0.43, 0.375, 0.315 },
				{ 2.35, 0.465, 0.405, 0.345 },
				{ 2.55, 0.5, 0.48, 0.4 },
				{ 2.74, 0.505, 0.445, 0.4 },
				{ 2.88, 0.48, 0.38, 0.365 },
				{ 2.97, 0.42, 0.33, 0.335 },
				{ 3.04, 0.33, 0.29, 0.31 },
			},
		})
		local suit, vest = arm.form, arm.hole
		-- Two panels cross in front, her left one on top: above 0 beside each of them, towards the neck.
		local function over(x: number, y: number): number
			return (x + 0.239) * 0.754 + (y - 2.997) * 0.656
		end
		local function under(x: number, y: number): number
			return (0.153 - x) * 0.719 + (y - 3.01) * 0.695
		end
		local function front(rule: any): any
			return function(x, y, z)
				return if z < 0 then rule(x, y) else -0.4
			end
		end
		local form = Lay.swell(w, suit, vest, 0.05)
		local body = w.Skin.over(form, { -1.6, 1.95, -0.65, 1.6, 3.2, 0.6 }, 0.142, { colour = white })
		Lay.trim(
			w,
			body,
			front(function(x, y)
				return -under(x, y)
			end),
			0.165,
			mint,
			INK
		)
		Cut.split(
			body,
			front(function(x, y)
				return under(x, y) - INK / 2
			end),
			pine
		)
		Cut.split(
			body,
			front(function(x, y)
				return -over(x, y)
			end),
			white
		)
		Lay.trim(
			w,
			body,
			front(function(x, y)
				return -over(x, y)
			end),
			0.155,
			mint,
			INK
		)
		-- Outside the armhole: the bare shoulder, then the long sleeve of the undersuit.
		Lay.on(w, body, function(x, y, z)
			return -vest(x, y, z)
		end, c.skin, INK)
		local function sleeve(x: number, y: number, z: number): number
			local far, p = arm.down(x, y, z)
			-- The bare shoulder looks out on the outer side only: from the front the sleeve goes up to the vest.
			local out = math.clamp((p.X + 0.08) / 0.24, 0, 1)
			local ring = 0.075 * out * math.clamp((0.42 - far) / 0.2, 0, 1)
			local top = far + 0.12 - 1.3 * p.Z * p.Z + 0.2 * (1 - out) ^ 2
			local side = -vest(x, y, z) - ring
			-- Round where the two meet.
			local h = math.max(0.12 - math.abs(top - side), 0)
			return math.min(top, side) - h * h / 0.48
		end
		Lay.on(w, body, sleeve, pine, INK)
		local shade = Lay.shade(vest, function(x, y, z)
			-- Along the under side of the sleeve.
			local _, p = arm.down(x, y, z)
			return if vest(x, y, z) < 0 then -p.X - 0.11 else -1
		end)
		w:Put(body, {
			name = "vest",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- Under the scarf, under the upper panel, above the sash.
					local lap = if z < 0 then 0.04 - math.abs(over(x, y) - 0.03) else -1
					return math.max(shade(x, y, z), lap, if vest(x, y, z) > 0 then y - 2.93 else -1)
				end,
			},
		})
		w:Cover(function(x, y, z)
			-- (Not up to her chin.)
			return math.max(suit(x, y, z) - 0.07, y - 3.1)
		end)

		-- Below the sash: her right panel comes to a corner on her thigh, her left one begins behind the ribbons.
		local HEM = 1.475
		local ROWS = {
			{ 2.06, 0.46, 0.4, 0.33 },
			{ 1.975, 0.505, 0.44, 0.37 },
			{ 1.9, 0.57, 0.48, 0.42 },
			{ 1.79, 0.632, 0.515, 0.49 },
			{ 1.67, 0.69, 0.535, 0.55 },
			{ HEM, 0.73, 0.55, 0.595 },
		}
		local hem = Hem.new({
			{ -180, HEM },
			{ -150, 1.495 },
			{ -122, 1.575 },
			{ -102, 1.65 },
			{ -75, 1.69 },
			{ -45, 1.6 },
			{ -24, 2.03 },
			{ 6, 2.03 },
			{ 26, 1.545 },
			{ 60, 1.66 },
			{ 102, 1.65 },
			{ 122, 1.575 },
			{ 150, 1.495 },
		}, { wide = 0.68, deep = 0.54 })
		local tails = Skirt.make(w, {
			rows = ROWS,
			sides = if w.far then 32 else 54,
			colour = mint,
			inside = Lay.tone(white),
			thick = 0.035,
			hem = hem,
		})
		local function outer(rule: any): any
			return function(x, y, z, a, _, k)
				return if Skirt.inside(x, z, a, k) then -0.4 else rule(x, y, z)
			end
		end
		Cut.split(
			tails,
			outer(function(x, y, z)
				return hem.far(x, y, z) - 0.135
			end),
			white
		)
		w:Put(tails, {
			name = "tails",
			bind = Skirt.close(w),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = outer(function(x: number, y: number, z: number): number
					return y - 1.955 + 0.03 * math.cos(math.atan2(x, -z) * 5)
				end),
			},
		})

		-- The sash: two turns, a knot on her left, three ends.
		local function turn(degrees: number): number
			return 2.165 + 0.012 * math.sin(math.rad(degrees * 2 + 40))
		end
		-- (Its first and last row are the line around it.)
		local sash = Loft.make({
			{ 1.985, 0.52, 0.462, 0.392 },
			{ 2.018, 0.522, 0.465, 0.395 },
			{ 2.09, 0.532, 0.477, 0.407 },
			{ 2.165, 0.522, 0.466, 0.397 },
			{ 2.25, 0.532, 0.476, 0.406 },
			{ 2.305, 0.522, 0.465, 0.395 },
			{ 2.338, 0.52, 0.462, 0.392 },
		}, {
			sides = if w.far then 18 else 34,
			bottom = false,
			top = false,
			crisp = 70,
			colour = { w.ink, mint, mint, mint, mint, w.ink },
		})
		w:Cover(Field.column({ { 1.9, 0.56, 0.5, 0.43 }, { 2.42, 0.56, 0.5, 0.43 } }, 0.02))
		Cut.line(sash, function(x, y, z)
			return y - turn(math.deg(math.atan2(x, -z)))
		end, 0.022, w.ink)
		w:Put(sash, {
			name = "sash",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local a = math.deg(math.atan2(x, -z))
					-- Under each turn, and creases that run to the knot.
					local low = 0.035 - math.abs(y - turn(a) + 0.035)
					local knot = math.abs(x + 0.26)
					local crease = if z < 0
						then 0.016 * (1 - knot / 0.4) - math.abs(y - 2.235 - 0.1 * (knot - 0.1))
						else -1
					return math.max(low, crease, 2.055 - y)
				end,
			},
		})
		local K = V(-0.26, 2.2, -0.475)
		Cut.split(sash, function(x, y, z)
			return if z > 0 or w.far then -1 else 0.034 - Field.egg(K.X, K.Y, K.Z, 0.115, 0.1, 0.12)(x, y, z)
		end, w.ink)
		local knot = w.Skin.over(
			Field.egg(K.X, K.Y, K.Z, 0.115, 0.1, 0.085),
			{ K.X - 0.2, K.Y - 0.2, K.Z - 0.2, K.X + 0.2, K.Y + 0.2, K.Z + 0.2 },
			0.065,
			{ colour = mint }
		)
		w:Put(knot, {
			name = "sash",
			far = false,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x, y)
					return K.Y - 0.045 - y + 0.25 * (x - K.X)
				end,
			},
		})
		-- Three ends hang from it.
		local function ribbon(path: { Vector3 }, wide: number, out: Vector3, fold: number)
			local shape, curve = Ribbon.make(w, {
				path = path,
				wide = wide,
				out = out,
				slant = 0.1,
				fold = fold,
				colour = mint,
				shade = Lay.tone(mint),
			})
			local chain = w:Chain({
				name = "sash",
				kind = "cloth",
				above = "root",
				points = w.Lock.along(curve, 4),
				stiff = 0.22,
				damp = 0.5,
				heavy = 0.6,
				wind = 1.3,
			})
			w:Put(shape, {
				name = "sashend",
				far = false,
				bind = chain,
				home = "waist",
				tones = false,
				line = INK,
			})
		end
		ribbon(
			{ V(-0.29, 2.12, -0.46), V(-0.4, 1.82, -0.57), V(-0.46, 1.5, -0.62), V(-0.5, 1.18, -0.66) },
			0.23,
			V(-0.45, 0, -1),
			-0.1
		)
		ribbon(
			{ V(-0.3, 2.12, -0.48), V(-0.42, 1.94, -0.63), V(-0.52, 1.72, -0.71), V(-0.61, 1.49, -0.77) },
			0.27,
			V(-0.55, 0, -1),
			-0.45
		)
		ribbon(
			{ V(-0.23, 2.12, -0.49), V(-0.205, 1.9, -0.6), V(-0.18, 1.66, -0.65), V(-0.16, 1.42, -0.68) },
			0.33,
			V(-0.2, 0, -1),
			-0.5
		)
	end,
}
