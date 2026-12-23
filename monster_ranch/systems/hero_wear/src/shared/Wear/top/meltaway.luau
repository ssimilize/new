--!native
-- Meltaway Tunic: a candle that wears itself. Short wide sleeves; collar, belt and hem are thick wax that runs down.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local V = Vector3.new

return {
	id = "meltaway",
	slot = "top",
	name = "Meltaway Tunic",
	set = "surge",
	tier = 3,
	channels = { "main", "second" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local wax, cloth = c.second, c.main
		local light = w.Colour.mix(wax, 0xFFFFFF, 0.8)
		local tint = Lay.tinted(w)
		local bind = w.Figure.bind

		-- The bodice, with bell sleeves that end above the elbow.
		local trunk = Field.column({
			{ 1.9, 0.53, 0.41, 0.43 },
			{ 2.1, 0.525, 0.41, 0.42 },
			{ 2.4, 0.565, 0.435, 0.43 },
			{ 2.66, 0.555, 0.42, 0.42 },
			{ 2.86, 0.45, 0.365, 0.37 },
			{ 3.02, 0.36, 0.32, 0.33 },
		}, 0.1)
		local LONG = 0.52
		local right = Field.put(
			Field.both(
				0.03,
				Field.rod({ 0, 0.04, 0 }, { 0.02, -0.75, 0 }, 0.23, 0.47),
				Field.plane(0, -1, 0, LONG)
			),
			bind("rightshoulder")
		)
		local bodice = Field.join(0.1, trunk, right, Field.flip(right))
		local arm = bind("rightshoulder"):Inverse()
		local function down(x: number, y: number, z: number): number
			return if math.abs(x) > 0.5 then -(arm * V(math.abs(x), y, z)).Y else 0
		end

		-- The collar of wax lies on the shoulders and runs down in drops, the longest one in front.
		local function lies(x: number, y: number, z: number): number
			return 0.565
				+ 0.03 * math.cos(math.atan2(x, -z) * 7 + 0.5)
				- math.sqrt((x * 0.84) ^ 2 + (y - 3.1) ^ 2 + z * z)
		end
		local runs, shine = Lay.drops(w, bodice, {
			{ { -0.04, 2.72, -0.6 }, 0.38, 0.082 },
			{ { 0.25, 2.74, -0.6 }, 0.16, 0.066 },
			{ { -0.34, 2.74, -0.55 }, 0.2, 0.066 },
			{ { 0.02, 2.72, 0.6 }, 0.2, 0.076 },
			{ { 0.3, 2.74, 0.55 }, 0.3, 0.074 },
			{ { -0.29, 2.74, 0.55 }, 0.15, 0.066 },
			{ { 0.6, 3.1, -0.12 }, 0.2, 0.066 },
			{ { -0.6, 3.1, 0.04 }, 0.24, 0.07 },
		})
		local hood = Lay.join(0.09, lies, runs)
		local form = Field.cut(
			0.03,
			Lay.swell(w, bodice, lies, 0.06),
			Field.rod({ 0, 2.8, 0 }, { 0, 3.5, 0 }, 0.3, 0.34)
		)
		local body = w.Skin.over(form, { -1.3, 1.95, -0.65, 1.3, 3.2, 0.65 }, 0.135, { colour = cloth })
		-- Dark inside the sleeves, and a seam over their hem.
		Cut.split(body, function(x, y, z)
			return down(x, y, z) - LONG + 0.014
		end, Cut.shade(cloth, 1.7))
		Cut.line(body, function(x, y, z)
			return down(x, y, z) - LONG + 0.085
		end, 0.014, Cut.shade(cloth, 1.3))
		Lay.on(w, body, hood, wax)
		Cut.split(body, shine, light)
		local folds = Cut.strokes({
			{ { V(-0.62, 2.58, 0), V(-0.62, 2.3, 0), V(-0.56, 2.0, 0) }, { 0.05, 0.15, 0.13 }, true },
			{ { V(0.62, 2.58, 0), V(0.62, 2.35, 0), V(0.56, 2.05, 0) }, { 0.05, 0.08, 0.04 }, true },
			{ { V(0.3, 2.1, -0.42), V(0.31, 2.2, -0.43), V(0.34, 2.31, -0.43) }, { 0.026, 0.018, 0 } },
			{ { V(-0.24, 2.1, -0.42), V(-0.25, 2.2, -0.43), V(-0.28, 2.33, -0.43) }, { 0.026, 0.018, 0 } },
			{ { V(0.12, 2.1, 0.42), V(0.13, 2.2, 0.43), V(0.15, 2.33, 0.43) }, { 0.026, 0.018, 0 } },
			{ { V(-0.3, 2.1, 0.42), V(-0.31, 2.19, 0.43), V(-0.33, 2.28, 0.43) }, { 0.026, 0.018, 0 } },
		}, bodice)
		w:Put(body, {
			name = "bodice",
			tones = { tint = tint, drawn = Lay.shade(hood, folds) },
		})
		w:Cover(bodice)

		-- Belt, skirt and hem are one piece of cloth: the wax on it is drawn, the form swells where it lies.
		local WAVES = 9
		local function wave(degrees: number, turn: number): number
			return math.cos(math.rad(degrees * WAVES + turn))
		end
		local ROWS = {
			{ 2.125, 0.5, 0.385, 0.395 },
			{ 2.12, 0.565, 0.45, 0.46 },
			{ 2.05, 0.595, 0.48, 0.49 },
			{ 1.95, 0.595, 0.48, 0.49 },
			{ 1.9, 0.575, 0.46, 0.475 },
			{ 1.7, 0.655, 0.54, 0.56 },
			{ 1.53, 0.705, 0.59, 0.61 },
			{ 1.46, 0.765, 0.65, 0.67 },
			{ 1.38, 0.775, 0.66, 0.68 },
			{ 1.32, 0.725, 0.61, 0.63 },
		}
		local skirt, over = Skirt.make(w, {
			rows = ROWS,
			sides = 45,
			folds = { 9, 0.014 },
			colour = cloth,
			thick = 0.06,
			lift = function(degrees, i)
				return if i >= 9
					then -0.055 * (0.5 + 0.5 * wave(degrees, 0)) ^ 0.7
					elseif i == 8 then -0.02 * wave(degrees, 0)
					else 0
			end,
		})
		local falls, spark = Lay.drops(w, over, {
			{ { 0.0, 1.96, -0.7 }, 0.32, 0.078 },
			{ { 0.27, 1.96, -0.7 }, 0.17, 0.066 },
			{ { -0.26, 1.96, -0.7 }, 0.22, 0.07 },
			{ { 0.7, 1.96, -0.16 }, 0.22, 0.07 },
			{ { 0.68, 1.96, 0.2 }, 0.13, 0.064 },
			{ { -0.7, 1.96, -0.1 }, 0.26, 0.072 },
			{ { -0.66, 1.96, 0.26 }, 0.14, 0.064 },
			{ { 0.04, 1.96, 0.7 }, 0.3, 0.078 },
			{ { 0.33, 1.96, 0.65 }, 0.17, 0.066 },
			{ { -0.28, 1.96, 0.65 }, 0.22, 0.07 },
		})
		local belt = Lay.join(0.09, function(_, y)
			return y - 1.945
		end, falls)
		local function hem(x: number, y: number, z: number): number
			return 1.525 + 0.04 * wave(math.deg(math.atan2(x, -z)), 180) - y
		end
		local function layer(x, y, z, a, b, k): number
			if Skirt.inside(x, z, a, k) then
				return -0.2
			end
			return math.max(belt(x, y, z, a, b, k), hem(x, y, z))
		end
		Lay.on(w, skirt, layer, wax)
		Cut.split(skirt, function(x, y, z, a, _, k)
			return if Skirt.inside(x, z, a, k) then -1 else spark(x, y, z)
		end, light)
		local pleats = {}
		for i = 0, 8 do
			local a = math.rad(i * 40 + 20)
			local function on(y: number, r: number): Vector3
				return V(math.sin(a) * r, y, -math.cos(a) * r * 0.85)
			end
			table.insert(pleats, { { on(1.5, 0.71), on(1.66, 0.67), on(1.82, 0.62) }, { 0.045, 0.026, 0 } })
		end
		local pleat = Cut.strokes(pleats, over)
		local shade = Lay.shade(layer, pleat)
		w:Put(skirt, {
			name = "skirt",
			bind = Skirt.bind(w, 1.98, 1.4),
			tones = {
				tint = tint,
				drawn = function(x, y, z, a, b, k): number
					return if Skirt.inside(x, z, a, k) then -1 else shade(x, y, z, a, b, k)
				end,
			},
		})
	end,
}
