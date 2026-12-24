--!native
-- Tailwind Coat: a captain's long crimson coat, open in front, with a golden border all around, two rows of golden buttons,
-- turned lapels and broad golden cuffs; its tails part behind. Below it a cream shirt with three ruffles at the collar, and a wide
-- belt with a round golden compass.
-- All places are read off the sheet (tools/cells.py crosswind grid 3.4 0).
local Hem = require(script.Parent.Parent.Parent.Build.Hem)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local Leaf = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Leaf)
local Tint = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Tint)
local V = Vector3.new

local INK = 0.034

return {
	id = "tailwindcoat",
	slot = "top",
	name = "Tailwind Coat",
	set = "crosswind",
	tier = 4,
	channels = { "main", "metal", "second", "accent" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c, mix = w.colours, w.Colour.mix
		local cloth, done = Lay.night(w, c.main)
		local gold = Tint.seen(c.metal, cloth, 0.16)
		local cream = mix(c.second, 0xFFFFFF, 0.42)
		local lining = Lay.tone(Lay.tone(cloth))
		local leather = mix(c.accent, 0x2B2230, 0.62)
		local pale = mix(gold, 0xFFFFFF, 0.5)

		-- ── The shirt ──
		local SHIRT = {
			{ 1.98, 0.4, 0.42, 0.35 },
			{ 2.25, 0.435, 0.44, 0.37 },
			{ 2.45, 0.45, 0.45, 0.38 },
			{ 2.65, 0.44, 0.43, 0.37 },
			{ 2.82, 0.4, 0.39, 0.355 },
			{ 3.04, 0.28, 0.3, 0.295 },
			{ 3.1, 0.25, 0.28, 0.27 },
		}
		local shirt = Loft.make(
			SHIRT,
			{ sides = if w.far then 12 else 18, bottom = false, top = false, colour = cream }
		)
		if not w.far then
			-- The placket: two broken lines below the ruffles.
			Cut.split(shirt, function(x, y, z)
				return if z > 0
						or y > 2.6
						or (y > 2.2 and y < 2.225)
					then -0.4
					else 0.007 - math.abs(math.abs(x) - 0.048)
			end, w.ink)
		end
		w:Put(shirt, {
			name = "shirt",
			bind = Torso.bind(w),
			line = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return if z > 0
						then 0.1
						else math.max(math.abs(x) - 0.2 + 0.02 * math.sin(y * 17), y - 2.3)
				end,
			},
		})
		w:Cover(function(x, y, z)
			return math.max(Field.column(SHIRT, 0.04)(x, y, z) - 0.07, y - 3.08)
		end)

		-- ── Three ruffles, one over the other, and two points of a collar ──
		local FOLDS = 8
		local function ruffle(
			name: string,
			top: { number },
			hem: { number },
			turn: number,
			valleys: { number }
		)
			local mid = {}
			for i = 1, 3 do
				mid[i] = top[i] + (hem[i] - top[i]) * (if i == 1 then 0.5 else 0.42)
			end
			local rows = {
				{ hem[1] + 0.03, hem[2] - 0.045, hem[3] - 0.045, 0.05, 0, -0.2, 3 },
				{ hem[1], hem[2], hem[3], 0.05, 0, -0.2, 3 },
				{ mid[1], mid[2], mid[3], 0.05, 0, -0.2, 2.5 },
				{ top[1], top[2], top[3], 0.05, 0, -0.2 },
			}
			local shape = Loft.make(rows, {
				sides = if w.far then 8 else 18,
				from = -86,
				to = 86,
				bottom = false,
				top = false,
				crisp = 80,
				colour = { Lay.tone(Lay.tone(cream)), cream, cream },
				wave = function(degrees, row)
					local much = if row <= 2 then 0.065 elseif row == 3 then 0.03 else 0
					much *= math.clamp((84 - math.abs(degrees)) / 25, 0, 1)
					return 1 + much * math.cos(math.rad(degrees * FOLDS + turn))
				end,
				lift = function(degrees, row)
					return if row <= 2
						then -0.03 * math.cos(math.rad(degrees * FOLDS + turn)) + 0.05 * (degrees / 86) ^ 2
						else 0
				end,
			})
			-- The creases fan out from above.
			local list = {}
			for _, x in valleys do
				local low = hem[1] + 0.06 + 0.02 * math.abs(x)
				table.insert(list, {
					{
						V(x * hem[2] * 0.45, top[1] - 0.03, 0),
						V(x * hem[2] * 0.8, (top[1] + low) / 2, 0),
						V(x * hem[2], low, 0),
					},
					{ 0.004, 0.0075, 0.009 },
				})
			end
			local creases = Cut.strokes(list)
			if not w.far then
				Cut.split(shape, function(x, y, z, a, _, k)
					return if a and k and a * x + k * (z + 0.2) < 0 then -0.4 else creases(x, y, 0)
				end, w.ink)
			end
			w:Put(shape, {
				name = name,
				bind = Torso.bind(w),
				far = true,
				line = function(_, _, z)
					return 0.03 * math.clamp((-0.24 - z) / 0.08, 0, 1)
				end,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						local a = math.deg(math.atan2(x / hem[2], -(z + 0.2) / hem[3]))
						local fold = -math.cos(math.rad(a * FOLDS + turn)) * 0.07
							- 0.042
							- 0.25 * math.max(0, y - mid[1])
						local under = 0.075 * math.clamp((y - top[1] + 0.13) / 0.1, 0, 1)
						return math.max(fold + under, x - hem[2] * 0.93)
					end,
				},
			})
		end
		ruffle("ruffle", { 2.6, 0.27, 0.27 }, { 2.36, 0.335, 0.42 }, 170, { -0.5, -0.05, 0.42 })
		ruffle("ruffle", { 2.82, 0.235, 0.24 }, { 2.585, 0.335, 0.365 }, 20, { -0.5, 0.02, 0.5 })
		ruffle("ruffle", { 3.06, 0.15, 0.18 }, { 2.81, 0.315, 0.32 }, 200, { -0.55, -0.12, 0.42 })
		if not w.far then
			local point = Leaf.make({
				at = Leaf.between(
					{ V(0.05, 3.13, -0.385), V(0.27, 3.17, -0.375) },
					{ V(0.1, 3.05, -0.405), V(0.24, 2.96, -0.425) }
				),
				cells = { 1, 1 },
				thick = 0.02,
				colour = cream,
			})
			w:Put(point, {
				name = "point",
				pair = true,
				bind = "waist",
				line = 0.026,
				tones = {
					tint = Lay.tone,
					drawn = function(_, y)
						return y - 3.07
					end,
				},
			})
		end

		-- ── The belt and the compass ──
		local belt = Loft.make({
			{ 1.71, 0.45, 0.45, 0.41 },
			{ 1.74, 0.475, 0.475, 0.43 },
			{ 2.04, 0.455, 0.47, 0.41 },
			{ 2.07, 0.43, 0.44, 0.39 },
		}, { sides = if w.far then 12 else 18, bottom = false, top = false, colour = leather })
		w:Put(belt, {
			name = "belt",
			bind = Torso.bind(w),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return if z > 0 then 0.1 else math.max(1.79 - y, math.abs(x) - 0.25)
				end,
			},
		})
		w:Cover(Field.column({ { 1.72, 0.47, 0.47, 0.43 }, { 2.06, 0.45, 0.46, 0.4 } }, 0.02))
		local R = 0.205
		local AT = CFrame.new(0, 1.87, -0.5) * CFrame.Angles(-math.pi / 2, 0, 0)
		local compass = Loft.make({
			{ 0, R - 0.03 },
			{ 0.03, R },
			{ 0.075, R },
			{ 0.105, R - 0.035 },
		}, { sides = if w.far then 12 else 20, bottom = false, crisp = 50, colour = gold })
		local face = mix(c.second, 0x6E6A5E, 0.3)
		local function round(r: number): any
			return function(x, y, z)
				return if y < 0.05 then -0.4 else r - math.sqrt(x * x + z * z)
			end
		end
		Lay.on(w, compass, round(R - 0.044), face, 0.022)
		if not w.far then
			local function star(r: number, thin: number, turn: number, colour: number)
				local inside = Cut.poly(Cut.star(r, thin, 4, turn))
				Cut.split(compass, function(x, y, z)
					return if y < 0.05 then -0.4 else inside(x, z)
				end, colour)
			end
			star(0.112, 0.3, 45, mix(face, w.ink, 0.72))
			star(0.15, 0.3, 0, w.ink)
			-- The needle: red, its light in the middle.
			star(0.078, 0.42, 0, mix(c.main, 0xE8402E, 0.6))
			Cut.split(compass, round(0.017), pale)
		end
		local back = AT:Inverse()
		w:Put(compass, {
			name = "compass",
			on = "waist",
			at = w.Figure.bind("waist"):Inverse() * AT,
			bind = Torso.bind(w),
			far = true,
			thin = false,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local p = back * V(x, y, z)
					local r = math.sqrt(p.X * p.X + p.Z * p.Z)
					-- The rim from below, and what it throws on the dial from above.
					return if r > R - 0.052
						then math.sqrt((p.X + 0.03) ^ 2 + (p.Z - 0.045) ^ 2) - R * 0.94
						else math.sqrt((p.X - 0.02) ^ 2 + (p.Z + 0.03) ^ 2) - R * 0.68
				end,
			},
		})
		if not w.far then
			-- Its crown with the ring, and the small hook it hangs from below.
			for _, one in { { 2.125, 0.036, 0.03 }, { 1.635, 0.03, 0.02 } } do
				w:Put(Loft.hoop(one[2], one[3], 0.03, { sides = 6, colour = gold }), {
					name = "ring",
					on = "waist",
					at = w.Figure.bind("waist"):Inverse()
						* CFrame.new(0, one[1], -0.53)
						* CFrame.Angles(-math.pi / 2, 0, 0),
					bind = Torso.bind(w),
					line = 0.022,
					thin = false,
					tones = false,
				})
			end
		end

		-- ── The coat ──
		local LOW = 0.7
		local ROWS = {
			{ 3.03, 0.36, 0.35, 0.34 },
			{ 2.93, 0.45, 0.42, 0.385 },
			{ 2.8, 0.52, 0.48, 0.42 },
			{ 2.55, 0.55, 0.53, 0.43 },
			{ 2.3, 0.565, 0.545, 0.45 },
			{ 2.05, 0.62, 0.55, 0.5 },
			{ 1.8, 0.71, 0.55, 0.57 },
			{ 1.5, 0.83, 0.49, 0.66 },
			{ 1.2, 0.95, 0.445, 0.755 },
			{ 0.92, 1.055, 0.435, 0.81 },
			{ LOW, 1.12, 0.44, 0.84 },
		}
		local FROM = 24
		-- Half of the opening at each height.
		local OPEN = {
			{ 3.05, 0.25 },
			{ 2.82, 0.305 },
			{ 2.6, 0.335 },
			{ 2.4, 0.31 },
			{ 2.2, 0.285 },
			{ 1.9, 0.325 },
			{ 1.6, 0.385 },
			{ 1.3, 0.46 },
			{ 1.0, 0.555 },
			{ 0.7, 0.675 },
		}
		local function half(y: number): number
			for i = 2, #OPEN do
				local p, q = OPEN[i - 1], OPEN[i]
				if y >= q[1] then
					return p[2] + (q[2] - p[2]) * math.clamp((p[1] - y) / (p[1] - q[1]), 0, 1)
				end
			end
			return OPEN[#OPEN][2]
		end
		local SIDES = if w.far then 26 else 42
		local STEP = (360 - 2 * FROM) / SIDES
		local PART = (if w.far then 1 else 2) * STEP -- (the corners of the parted tails lie on columns of the net)
		local size = { wide = 1.08, deep = 0.62 }
		local LEAST = 0.75
		local hem = Hem.new({
			{ -180, 1.52 },
			{ PART - 180, LEAST },
			{ -135, 0.85 },
			{ -90, 0.84 },
			{ -55, 0.78 },
			{ -FROM, 0.72 },
			{ FROM, 0.72 },
			{ 55, 0.78 },
			{ 90, 0.84 },
			{ 135, 0.85 },
			{ 180 - PART, LEAST },
		}, size)
		-- The same without the parting, whose border is measured by itself.
		local plain = Hem.new({
			{ -180, LEAST - 0.01 },
			{ -135, 0.85 },
			{ -90, 0.84 },
			{ -55, 0.78 },
			{ -FROM, 0.72 },
			{ FROM, 0.72 },
			{ 55, 0.78 },
			{ 90, 0.84 },
			{ 135, 0.85 },
		}, size)
		local coat, body = Skirt.make(w, {
			rows = ROWS,
			inner = { 7, 9, 11 },
			sides = SIDES,
			from = FROM,
			to = 360 - FROM,
			colour = cloth,
			inside = lining,
			thick = 0.03,
			hem = hem,
			front = function(y)
				-- (Skirt counts with a round front; this one is an egg, and x shall be exact.)
				local k = 2
				while k < #ROWS and ROWS[k][1] > y do
					k += 1
				end
				local wide, deep = ROWS[k][2], ROWS[k][3]
				local cot = deep * math.sqrt(math.max(1 / half(y) ^ 2 - 1 / wide ^ 2, 0))
				return deep / math.sqrt(1 + cot * cot)
			end,
		})
		local inside = Skirt.inside
		local function outer(rule: any): any
			return function(x, y, z, a, _, k)
				return if inside(x, z, a, k) then -0.4 else rule(math.abs(x), y, z)
			end
		end
		-- Studs from the parting behind, above 0 on the cloth.
		local TOP, SIDE = 1.52, 1.11 * math.sin(math.rad(PART))
		local LONG = math.sqrt(SIDE ^ 2 + (TOP - LEAST) ^ 2)
		local function parting(x: number, y: number, z: number): number
			if z < 0 then
				return 0.6
			end
			if y > TOP then
				return math.sqrt(x * x + (y - TOP) ^ 2)
			end
			return (x * (TOP - LEAST) - (TOP - y) * SIDE) / LONG
		end
		-- The lapel: what lies inside of this outline is turned over; farther down it is the front edge.
		local TRIM = 0.09
		local lapel = Cut.poly({
			{ 0, 2.9 },
			{ 0.33, 2.805 },
			{ 0.525, 2.655 },
			{ 0.385, 2.22 },
			{ 0.325 + TRIM, 1.9 },
			{ 0.385 + TRIM, 1.6 },
			{ 0.46 + TRIM, 1.3 },
			{ 0.555 + TRIM, 1.0 },
			{ 0.68 + TRIM, 0.6 },
			{ 0, 0.6 },
		})
		-- The border: a golden band at the front edge, the hem and the parting, and along the lapel.
		local function border(x: number, y: number, z: number): number
			local band = math.max(0.115 - plain.far(x, y, z), 0.085 - parting(x, y, z))
			if z < 0 then
				local d = lapel(x, y)
				local edge = if y > 2.2 then 0.05 - math.abs(d - 0.05) else d
				band = math.max(band, edge)
			end
			return band
		end
		Lay.on(w, coat, outer(border), gold, INK * 0.9)
		if not w.far then
			-- The seam down the back.
			Cut.split(
				coat,
				outer(function(x, y, z)
					return if z < 0 or y < TOP then -0.4 else 0.009 - x
				end),
				w.ink
			)
		end
		local buttons = {}
		for i, o in
			{ { 0.47, 2.2, 0.05 }, { 0.51, 1.9, 0.066 }, { 0.605, 1.53, 0.074 }, { 0.72, 1.17, 0.078 } }
		do
			local p = w.Patch.onto(body, V(o[1], o[2], -0.5))
			buttons[i] = { p.X, p.Y, p.Z, o[3] }
		end
		local dots = Lay.dots(buttons, true)
		local shine = {}
		for i, o in buttons do
			shine[i] = { o[1] + 0.22 * o[4], o[2] + 0.38 * o[4], o[3], 0.3 * o[4] }
		end
		local glint = Lay.dots(shine, true)
		Lay.on(w, coat, outer(dots), gold, INK * 0.9)
		if not w.far then
			Cut.split(coat, outer(glint), pale)
		end
		-- Where her arms hang down lies a line, as around an armhole.
		local function side(x: number, y: number, z: number): number
			local down = math.max(2.7 - y, -0.2)
			return math.abs(x) - 0.45 - (0.115 + 0.025 * math.clamp(z / 0.2, -1, 1)) * down
		end
		-- It goes with her thighs in front, less behind, and from the knee on with the shins.
		local index, soft = w.Figure.INDEX, w.Bind.soft
		local function hang(x: number, y: number, z: number, out: { number }): number
			local chest = soft(1.88, 2.36, y)
			local behind = soft(-0.05, 0.55, z)
			local legs = (1 - soft(1.25 - 0.3 * behind, 1.95, y)) * (0.97 - 0.2 * behind)
			local shin = (1 - soft(0.84, 1.24, y)) * (0.55 - 0.05 * behind)
			local right = soft(-0.36, 0.36, x)
			out[1], out[2] = index.root, (1 - legs) * (1 - chest)
			out[3], out[4] = index.waist, (1 - legs) * chest
			out[5], out[6] = index.righthip, legs * right * (1 - shin)
			out[7], out[8] = index.lefthip, legs * (1 - right) * (1 - shin)
			out[9], out[10] = index.rightknee, legs * right * shin
			out[11], out[12] = index.leftknee, legs * (1 - right) * shin
			return 6
		end
		w:Put(coat, {
			name = "coat",
			bind = hang,
			line = function(_, y, z)
				return INK * math.clamp(((if z < 0 then 2.86 else 2.95) - y) / 0.04, 0, 1)
			end,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if inside(x, z, a, k) then
						return 0.3
					end
					local u = math.abs(x)
					local on = dots(x, y, z)
					if on > 0 then
						-- A crescent below on each button.
						return -Lay.dots(buttons, true)(u - 0.012, y - 0.022, z)
					end
					local under = dots(x, y + 0.03, z)
					local pit =
						math.min(side(x, y, z) - 0.02 - 0.35 * math.max(0, 2.1 - y), 2.95 - y, y - 1.3)
					local left = -x - 0.72 - 0.36 * (1.6 - y)
					local turned = if z < 0
						then math.min(-lapel(u, y), lapel(u + 0.01, y + 0.05), y - 2.15)
						else -1
					local fold = if z > 0 then y - 2.6 + 0.25 * u else -1
					return math.max(pit, left, under, turned, fold, y - 2.88)
				end,
			},
		})
		w:Cover(function(x, y, z)
			-- (Only what the coat always lies on: not her legs, one sees them in front.)
			return if y > 3.06 or y < 1.9 then 0.3 else math.max(body(x, y, z) + 0.02, 0.27 - math.abs(x) - z)
		end)

		-- ── The collar: turned down over the shoulders, its golden edge comes to a point at each side ──
		local OPENING = 28
		local function forward(degrees: number): number
			local a = math.min(degrees, 360 - degrees)
			return math.clamp((95 - a) / (95 - OPENING), 0, 1)
		end
		local collar = Loft.make({
			{ 3.0, 0.42, 0.41, 0.36 },
			{ 2.935, 0.63, 0.475, 0.47 },
			{ 2.95, 0.66, 0.5, 0.495 },
			{ 3.01, 0.622, 0.49, 0.48 },
			{ 3.03, 0.605, 0.485, 0.472 },
			{ 3.1, 0.52, 0.45, 0.43 },
			{ 3.14, 0.45, 0.4, 0.39 },
			{ 3.08, 0.38, 0.35, 0.34 },
		}, {
			sides = if w.far then 14 else 22,
			from = OPENING,
			wave = function(degrees, row)
				-- The points.
				local a = math.min(degrees, 360 - degrees)
				return 1 + (if row >= 2 and row <= 5 then 0.11 * math.exp(-((a - 74) / 17) ^ 2) else 0)
			end,
			to = 360 - OPENING,
			bottom = false,
			top = false,
			crisp = 60,
			colour = {
				lining,
				gold,
				if w.far then gold else cloth,
				if w.far then gold else cloth,
				cloth,
				cloth,
				lining,
			},
			lift = function(degrees, row)
				local k = forward(degrees)
				return if row >= 2 and row <= 5 then -0.12 * k * k elseif row == 6 then -0.03 * k else 0
			end,
		})
		if not w.far then
			Lay.on(w, collar, function(x, y, z, a, _, k)
				if a and k and a * x + k * z < 0 then
					return 0.05
				end
				local f = forward(math.deg(math.atan2(math.abs(x) / 0.63, -z / 0.485)))
				return 2.935 - 0.12 * f * f + 0.078 - y
			end, gold, INK * 0.9)
		end
		w:Put(collar, {
			name = "collar",
			bind = "waist",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return math.max(
						-x - 0.4,
						if z < 0 then 0.5 - math.abs(x) - (y - 2.9) * 1.2 - 0.12 else -1
					)
				end,
			},
		})

		-- ── The sleeves, and the broad golden cuffs turned up over them ──
		local wrist = -w.M.upper - w.M.fore
		local CUFF = 0.43
		local top = wrist + CUFF
		local sleeve = Loft.make({
			{ wrist + 0.2, 0.14, 0.17, 0.17 },
			{ wrist - 0.02, 0.215, 0.31, 0.31 },
			{ wrist, 0.25, 0.352, 0.352 },
			{ top - 0.03, 0.268, 0.37, 0.37 },
			{ top, 0.255, 0.352, 0.352 },
			{ top - 0.005, 0.2, 0.275, 0.275 },
			{ top + 0.028, 0.186, 0.268, 0.268 },
			{ -0.28, 0.178, 0.25, 0.25 },
			{ -0.08, 0.187, 0.23, 0.235 },
			{ 0.08, 0.168, 0.19, 0.195 },
			{ 0.17, 0.08, 0.1, 0.1 },
		}, {
			sides = if w.far then 12 else 18,
			bottom = false,
			crisp = 60,
			colour = { lining, gold, gold, gold, gold, w.ink, cloth, cloth, cloth, cloth },
		})
		local knob = { { 0.268, wrist + 0.235, 0.09, 0.1 } }
		local stud = Lay.dots(knob)
		if not w.far then
			Lay.on(w, sleeve, stud, gold, INK * 0.8)
			Cut.split(sleeve, Lay.dots({ { 0.27, wrist + 0.262, 0.065, 0.045 } }), pale)
		end
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y, z)
					if y < top then
						-- The lower edge of the cuff, the side to the body, the button and below it.
						local on = stud(x, y, z)
						local bead = if on > 0 then -stud(x, y - 0.03, z - 0.012) else stud(x, y + 0.03, z)
						return math.max(wrist + 0.07 - y, -x - 0.13, bead)
					end
					return math.max(y - 0.1, top + 0.075 - y, -x - 0.07 + 0.04 * (y + 1))
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, wrist + 0.02, 0 }, 0.31, 0.24),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		done()
	end,
}
